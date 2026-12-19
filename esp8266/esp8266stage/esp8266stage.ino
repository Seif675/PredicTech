#include <ESP8266WiFi.h>
#include <WiFiClientSecure.h>
#include <PubSubClient.h>

const char* WIFI_SSID     = "YOUR_WIFI_SSID";
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";


const char* MQTT_BROKER   = "YOUR_CLUSTER.s1.eu.hivemq.cloud";
const int   MQTT_PORT     = 8883;
const char* MQTT_USER     = "YOUR_HIVEMQ_USER";
const char* MQTT_PASSWORD = "YOUR_HIVEMQ_PASSWORD";

const char* TOPIC_STATUS  = "iot/moteur/status";
const char* TOPIC_ALERTE  = "iot/moteur/alerte";

WiFiClientSecure espClient;
PubSubClient mqttClient(espClient);
unsigned long lastPublish = 0;

void connectWiFi() {
    WiFi.disconnect();
    delay(100);
    WiFi.mode(WIFI_STA);
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
    Serial.print("\n[WiFi] Connexion");
    int t = 0;
    while (WiFi.status() != WL_CONNECTED && t < 30) {
        delay(500); Serial.print("."); t++;
    }
    if (WiFi.status() == WL_CONNECTED)
        Serial.println("\n[WiFi] OK ! IP: " + WiFi.localIP().toString());
    else
        Serial.println("\n[WiFi] ECHEC !");
}

// ✅ TEST COUCHE 1 : Résolution DNS
bool testDNS() {
    Serial.print("[DNS] Résolution de " + String(MQTT_BROKER) + " ... ");
    IPAddress ip;
    if (WiFi.hostByName(MQTT_BROKER, ip)) {
        Serial.println("OK → " + ip.toString());
        return true;
    } else {
        Serial.println("ECHEC ❌ (DNS bloqué ou pas d'internet)");
        return false;
    }
}

// ✅ TEST COUCHE 2 : Connexion TCP brute (sans TLS)
bool testTCP() {
    Serial.print("[TCP] Connexion port 8883 ... ");
    WiFiClient raw;
    raw.setTimeout(5000);
    if (raw.connect(MQTT_BROKER, 8883)) {
        Serial.println("OK ✅ (port 8883 ouvert)");
        raw.stop();
        return true;
    } else {
        Serial.println("ECHEC ❌ (port 8883 BLOQUÉ par firewall/routeur)");
        return false;
    }
}

// ✅ TEST COUCHE 3 : Connexion TLS
bool testTLS() {
    Serial.print("[TLS] Handshake port 8883 ... ");
    espClient.setInsecure();
    espClient.setTimeout(15);  // 15 secondes pour le handshake TLS
    if (espClient.connect(MQTT_BROKER, 8883)) {
        Serial.println("OK ✅ (TLS fonctionne)");
        espClient.stop();
        return true;
    } else {
        Serial.println("ECHEC ❌ (TLS échoue - cert ou timeout)");
        return false;
    }
}

void connectMQTT() {
    espClient.setInsecure();
    espClient.setTimeout(15);
    mqttClient.setServer(MQTT_BROKER, MQTT_PORT);
    mqttClient.setBufferSize(512);
    mqttClient.setKeepAlive(60);

    String clientId = "ESP8266-PFE-" + String(ESP.getChipId());
    int t = 0;
    while (!mqttClient.connected() && t < 5) {
        Serial.print("[MQTT] Connexion HiveMQ Cloud...");
        if (mqttClient.connect(clientId.c_str(), MQTT_USER, MQTT_PASSWORD)) {
            Serial.println(" CONNECTÉ ✅");
            mqttClient.publish("iot/moteur/ping", "ESP8266 Online");
        } else {
            Serial.printf(" ECHEC code=%d → Retry 3s\n", mqttClient.state());
            delay(3000); t++;
        }
    }
}

void parseAndPublish(String raw) {
    raw.trim();
    int p1 = raw.indexOf('|');
    int p2 = raw.indexOf('|', p1 + 1);

    if (p1 == -1 || p2 == -1) {
        Serial.println("[PARSE] Format invalide: " + raw);
        return;
    }

    String status  = raw.substring(0, p1);
    status.trim();

    String courant = raw.substring(p1 + 1, p2);
    courant.trim();
    if (courant.startsWith("I=")) courant = courant.substring(2);
    if (courant.endsWith("A"))   courant = courant.substring(0, courant.length() - 1);

    String sim = raw.substring(p2 + 1);
    sim.trim();
    if (sim.startsWith("Sim=")) sim = sim.substring(4);
    if (sim.endsWith("%"))      sim = sim.substring(0, sim.length() - 1);

    Serial.printf("[PARSE] %s | I=%sA | Sim=%s%%\n",
                  status.c_str(), courant.c_str(), sim.c_str());

    if (!mqttClient.connected()) {
        Serial.printf("[MQTT] ⚠️ Plus connecté ! state=%d → Reconnexion...\n", mqttClient.state());
        connectMQTT();
        return;
    }

    char json[256];
    snprintf(json, sizeof(json),
        "{\"status\":\"%s\",\"courant\":%s,\"similarite\":%s,"
        "\"unite\":\"Amperes\",\"seuil\":80,\"source\":\"STM32-ACS712\"}",
        status.c_str(), courant.c_str(), sim.c_str()
    );

    bool ok = mqttClient.publish(TOPIC_STATUS, json, false);
    Serial.printf("[MQTT] %s (state=%d, len=%d)\n",
                  ok ? "✅ Publié !" : "❌ ECHEC publication",
                  mqttClient.state(), strlen(json));

    if (status == "ANOMALY") {
        char alerte[128];
        snprintf(alerte, sizeof(alerte),
            "{\"message\":\"ANOMALIE DETECTEE\",\"courant\":%s}", courant.c_str());
        mqttClient.publish(TOPIC_ALERTE, alerte, false);
    }
}

void setup() {
    Serial.begin(115200);
    delay(500);
    Serial.println("\n=== ESP8266 MQTT HiveMQ Cloud - DIAGNOSTIC ===");
    connectWiFi();

    // ✅ TESTS SÉQUENTIELS : arrêt si une couche échoue
    if (!testDNS()) { Serial.println("🛑 Arrêt : pas de DNS"); return; }
    if (!testTCP()) { Serial.println("🛑 Arrêt : port 8883 bloqué → essaie hotspot mobile"); return; }
    if (!testTLS()) { Serial.println("⚠️ TLS échoue mais on tente MQTT quand même..."); }

    connectMQTT();
    while (Serial.available()) Serial.read();
}

void loop() {
    if (!mqttClient.connected()) {
        Serial.println("[MQTT] Reconnexion...");
        connectMQTT();
    }
    mqttClient.loop();

    if (Serial.available()) {
        String data = Serial.readStringUntil('\n');
        data.trim();
        if (data.length() > 0) {
            unsigned long now = millis();
            if (now - lastPublish >= 1000) {
                lastPublish = now;
                if (data.startsWith("NOMINAL") || data.startsWith("ANOMALY")) {
                    parseAndPublish(data);
                } else {
                    Serial.println("[STM32] " + data);
                }
            }
        }
    }
    yield();
}
