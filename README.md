# PredicTech

**Système IoT de maintenance prédictive basé sur STM32 et NanoEdge AI**

PredicTech surveille le courant d'un moteur électrique. Une carte STM32F407 détecte les anomalies localement avec une bibliothèque NanoEdge AI, une passerelle ESP8266 publie les résultats sur HiveMQ Cloud, et une application Flutter les affiche en temps réel.

Projet réalisé pendant un stage d'initiation chez CSF (Conseil, Solution, Formation), 2026.

![Montage STM32 + ESP8266 + potentiomètre](photos/montage_stm32_esp8266.jpg)

## Architecture

```
ACS712 / potentiomètre
        │  analogique (PA1)
        ▼
STM32F407 + NanoEdge AI
        │  UART 115200 (PA2)
        ▼
ESP8266 (NodeMCU)
        │  Wi-Fi, MQTT/TLS port 8883
        ▼
HiveMQ Cloud ──► Application Flutter ◄──► Firebase (authentification, chat)
```

![Architecture globale](photos/architecture_globale.png)

## Contenu du dépôt

| Dossier | Contenu |
|---|---|
| `stm32/ACS_Sensor` | Firmware STM32CubeIDE : lecture ADC, apprentissage, détection, envoi UART |
| `nanoedge/libneai_acs-sensor_8` | Bibliothèque exportée de NanoEdge AI Studio, avec émulateur et documentation |
| `esp8266/esp8266stage` | Passerelle UART → MQTT (Arduino) |
| `flutter_app` | Application mobile |
| `videos` | Vidéos de démonstration |
| `photos` | Montage et captures de l'application |
| `docs` | [Rapport de stage](docs/Rapport_de_stage_PredicTech.pdf) et [présentation de soutenance](docs/Presentation_Soutenance_PredicTech.pdf) |

## Vidéos

- [Démonstration complète](videos/demonstration_prototype.mp4) (1 min 42) : du capteur à l'application
- [Démonstration courte](videos/demonstration_courte.mp4) (1 min 05)
- [Validation NanoEdge AI avec le Serial Emulator](videos/validation_nanoedge_serial_emulator.mp4)

## Câblage

| De | Vers |
|---|---|
| Curseur du potentiomètre (ou sortie ACS712) | STM32 `PA1` |
| Extrémités du potentiomètre | `3V` et `GND` du STM32 |
| STM32 `PA2` (USART2 TX) | ESP8266 `RX` (GPIO3) |
| STM32 `GND` | ESP8266 `GND` |

- `PA1` ne doit pas dépasser 3,3 V. L'ACS712 est alimenté en 5 V : prévoir un pont diviseur sur sa sortie et adapter la conversion dans `main.c`.
- `RX` est partagé avec l'USB : **débrancher le fil PA2 → RX pendant le téléversement** de l'ESP8266.

## Mise en route

### 1. STM32

1. STM32CubeIDE : *File > Import > Existing Projects into Workspace*, choisir `stm32/ACS_Sensor`.
2. Compiler puis flasher la carte STM32F407 Discovery.
3. Appuyer sur le bouton bleu (`PA0`) pour lancer l'apprentissage, en gardant un courant normal.

| LED | Signification |
|---|---|
| Bleue (PD15) | Apprentissage en cours |
| Verte (PD12) | État nominal |
| Orange (PD13) | Anomalie (similarité < 80 %) |
| Rouge (PD14) | Erreur d'initialisation |

Trame envoyée : `NOMINAL|2.62|100` ou `ANOMALY|4.10|45` (état, courant en A, similarité en %).

### 2. ESP8266

1. Arduino IDE : installer le paquet de cartes **esp8266** et la bibliothèque **PubSubClient**.
2. Remplir les valeurs `YOUR_...` en haut de `esp8266stage.ino`.
3. Carte **NodeMCU 1.0 (ESP-12E Module)**, puis téléverser.

| Topic MQTT | Rôle |
|---|---|
| `iot/moteur/status` | État, courant et similarité |
| `iot/moteur/alerte` | Message envoyé en cas d'anomalie |
| `iot/moteur/ping` | Connexion de la passerelle |

### 3. Application Flutter

```
cd flutter_app
flutter pub get
flutter run
```

## Identifiants à configurer

Aucun mot de passe n'est publié dans ce dépôt. Valeurs à remplacer :

| Valeur | Fichier |
|---|---|
| `YOUR_WIFI_SSID`, `YOUR_WIFI_PASSWORD` | `esp8266/esp8266stage/esp8266stage.ino` |
| `YOUR_CLUSTER`, `YOUR_HIVEMQ_USER`, `YOUR_HIVEMQ_PASSWORD` | `esp8266stage.ino` et `flutter_app/lib/core/providers/sensor_provider.dart` |
| `YOUR_ADMIN_PASSWORD` | `flutter_app/lib/core/providers/auth_provider.dart` |

Les clés Firebase présentes dans l'application sont des clés client : l'accès aux données est contrôlé par les règles Firebase.

## Limites du prototype

- Les essais utilisent un potentiomètre qui simule le capteur de courant.
- L'ESP8266 utilise `setInsecure()` : la liaison est chiffrée mais le certificat du broker n'est pas vérifié.

## Captures

| Tableau de bord | Alertes | Administration |
|---|---|---|
| ![](photos/app_dashboard.png) | ![](photos/app_alertes.png) | ![](photos/app_admin.png) |

## Auteur

Seif El Islam Elanes
