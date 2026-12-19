# PredicTech

**Français** | [English](README_EN.md)

![STM32](https://img.shields.io/badge/STM32-03234B?style=flat&logo=stmicroelectronics&logoColor=white)
![NanoEdge AI](https://img.shields.io/badge/NanoEdge_AI-03234B?style=flat&logo=stmicroelectronics&logoColor=white)
![ESP8266 / ESP32](https://img.shields.io/badge/ESP8266_%7C_ESP32-E7352C?style=flat&logo=espressif&logoColor=white)
![MQTT](https://img.shields.io/badge/MQTT-660066?style=flat&logo=mqtt&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-DD2C00?style=flat&logo=firebase&logoColor=white)

**Système IoT de maintenance prédictive basé sur STM32 et NanoEdge AI**

PredicTech surveille le courant d'un moteur électrique. Une carte STM32F407 détecte les anomalies localement avec une bibliothèque NanoEdge AI, une passerelle Wi-Fi (ESP8266 ou ESP32) publie les résultats sur HiveMQ Cloud, et une application Flutter les affiche en temps réel.

![Démonstration : le courant change, la carte détecte l'anomalie, l'alerte arrive dans l'application](media/demo.gif)

Projet réalisé pendant un stage d'initiation chez CSF (Conseil, Solution, Formation), 2026. Le stage utilisait un ESP8266 ; une version ESP32 a été ajoutée ensuite.

## Innovation

- **L'IA tourne dans la carte, pas dans le cloud** : le STM32 détecte l'anomalie sur place, même sans Internet.
- **Elle apprend chez le client** : un appui sur un bouton et la carte apprend le courant normal de son propre moteur.
- **Un modèle minuscule** : environ 0,1 Ko de RAM, sur un microcontrôleur à bas coût.
- **L'alerte arrive sur le téléphone** : de la mesure à l'application Flutter en temps réel, par MQTT chiffré.

## Résultats

| Mesure | Valeur |
|---|---|
| Exactitude équilibrée | 99,5 % |
| Anomalies détectées | 300 / 300 |
| Mesures normales reconnues | 297 / 300 |
| Empreinte du modèle | environ 0,1 Ko de RAM et 0,1 Ko de Flash |

Ces chiffres viennent du benchmark NanoEdge AI Studio sur le jeu de données préparé, avec un potentiomètre qui simule le capteur. Ils ne remplacent pas des essais sur un moteur réel.

## Architecture

```
ACS712 / potentiomètre
        │  analogique (PA1)
        ▼
STM32F407 + NanoEdge AI
        │  UART 115200 (PA2)
        ▼
ESP8266 (NodeMCU) ou ESP32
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
| `esp8266/esp8266stage` | Passerelle UART → MQTT, version du stage (Arduino) |
| `esp32/esp32stage` | La même passerelle pour ESP32 (Arduino) |
| `flutter_app` | Application mobile |
| `media` | GIF de démonstration et schéma de câblage |
| `videos` | Vidéos de démonstration |
| `photos` | Montage et captures de l'application |
| `docs` | [Rapport de stage](docs/Rapport_de_stage_PredicTech.pdf) et [présentation de soutenance](docs/Presentation_Soutenance_PredicTech.pdf), [présentation courte](docs/Presentation_Courte_PredicTech.pdf) (version ESP32, avec Ala Toumi) |

## Vidéos

- [Démonstration du prototype](videos/demonstration_courte.mp4) (1 min 05) : du capteur à l'application
- [Validation NanoEdge AI avec le Serial Emulator](videos/validation_nanoedge_serial_emulator.mp4)

## Câblage

![Schéma de câblage](media/cablage.png)

| De | Vers |
|---|---|
| Curseur du potentiomètre (ou sortie ACS712) | STM32 `PA1` |
| Extrémités du potentiomètre | `3V` et `GND` du STM32 |
| STM32 `PA2` (USART2 TX) | ESP8266 `RX` (GPIO3) **ou** ESP32 `GPIO16` |
| STM32 `GND` | `GND` de l'ESP |

- `PA1` ne doit pas dépasser 3,3 V. L'ACS712 est alimenté en 5 V : prévoir un pont diviseur sur sa sortie et adapter la conversion dans `main.c`.
- Sur l'ESP8266, `RX` est partagé avec l'USB : **débrancher le fil PA2 → RX pendant le téléversement**. Ce n'est pas nécessaire avec l'ESP32 sur `GPIO16`.

![Montage STM32 + ESP8266 + potentiomètre](photos/montage_stm32_esp8266.jpg)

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

### 2. Passerelle Wi-Fi : ESP8266 ou ESP32

Les deux versions publient les mêmes messages : le STM32 et l'application ne changent pas.

**ESP8266**

1. Arduino IDE : installer le paquet de cartes **esp8266** et la bibliothèque **PubSubClient**.
2. Remplir les valeurs `YOUR_...` en haut de `esp8266stage.ino`.
3. Carte **NodeMCU 1.0 (ESP-12E Module)**, puis téléverser.

**ESP32**

1. Arduino IDE : installer le paquet de cartes **esp32** (testé avec la version 2.0.17) et la bibliothèque **PubSubClient**.
2. Remplir les valeurs `YOUR_...` en haut de `esp32stage.ino`.
3. Carte **ESP32 Dev Module**, puis téléverser.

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
| `YOUR_WIFI_SSID`, `YOUR_WIFI_PASSWORD` | `esp8266stage.ino` ou `esp32stage.ino` |
| `YOUR_CLUSTER`, `YOUR_HIVEMQ_USER`, `YOUR_HIVEMQ_PASSWORD` | `esp8266stage.ino` ou `esp32stage.ino`, et `flutter_app/lib/core/providers/sensor_provider.dart` |
| `YOUR_ADMIN_PASSWORD` | `flutter_app/lib/core/providers/auth_provider.dart` |

Les clés Firebase présentes dans l'application sont des clés client : l'accès aux données est contrôlé par les règles Firebase.

## Limites du prototype

- Les essais utilisent un potentiomètre qui simule le capteur de courant.
- L'ESP8266 et l'ESP32 utilisent `setInsecure()` : la liaison est chiffrée mais le certificat du broker n'est pas vérifié.

## Captures

| Tableau de bord | Alertes | Administration |
|---|---|---|
| ![](photos/app_dashboard.png) | ![](photos/app_alertes.png) | ![](photos/app_admin.png) |

## Licence

Le code de ce projet est sous [licence MIT](LICENSE). Elle ne couvre pas les composants tiers, qui gardent leur propre licence : la bibliothèque NanoEdge AI (`nanoedge/`, `stm32/ACS_Sensor/NanoEdgeAI/`) et les pilotes STM32 HAL/CMSIS (`stm32/ACS_Sensor/Drivers/`). Elle ne couvre pas non plus les documents du dossier `docs/`.

## Auteur

Seif El Islam Elanes
