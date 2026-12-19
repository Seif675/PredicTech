# PredicTech

[Français](README.md) | **English**

![STM32](https://img.shields.io/badge/STM32-03234B?style=flat&logo=stmicroelectronics&logoColor=white)
![NanoEdge AI](https://img.shields.io/badge/NanoEdge_AI-03234B?style=flat&logo=stmicroelectronics&logoColor=white)
![ESP8266 / ESP32](https://img.shields.io/badge/ESP8266_%7C_ESP32-E7352C?style=flat&logo=espressif&logoColor=white)
![MQTT](https://img.shields.io/badge/MQTT-660066?style=flat&logo=mqtt&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-DD2C00?style=flat&logo=firebase&logoColor=white)

**IoT predictive maintenance system based on STM32 and NanoEdge AI**

PredicTech monitors the current of an electric motor. An STM32F407 board detects anomalies locally with a NanoEdge AI library, a Wi-Fi gateway (ESP8266 or ESP32) publishes the results to HiveMQ Cloud, and a Flutter app displays them in real time.

![Demo: the current changes, the board detects the anomaly, the alert reaches the app](media/demo.gif)

Built during an internship at CSF (Conseil, Solution, Formation) in 2026. The internship used an ESP8266; an ESP32 version was added later.

## Innovation

- **The AI runs on the board, not in the cloud**: the STM32 detects the anomaly on site, even without Internet.
- **It learns on site**: press a button and the board learns the normal current of its own motor.
- **A tiny model**: about 0.1 KB of RAM, on a low-cost microcontroller.
- **The alert reaches the phone**: from the reading to the Flutter app in real time, over encrypted MQTT.

## Results

| Metric | Value |
|---|---|
| Balanced accuracy | 99.5% |
| Anomalies detected | 300 / 300 |
| Normal readings recognised | 297 / 300 |
| Model footprint | about 0.1 KB of RAM and 0.1 KB of Flash |

These figures come from the NanoEdge AI Studio benchmark on the prepared dataset, with a potentiometer simulating the sensor. They do not replace tests on a real motor.

## Architecture

```
ACS712 / potentiometer
        │  analog (PA1)
        ▼
STM32F407 + NanoEdge AI
        │  UART 115200 (PA2)
        ▼
ESP8266 (NodeMCU) or ESP32
        │  Wi-Fi, MQTT/TLS port 8883
        ▼
HiveMQ Cloud ──► Flutter app ◄──► Firebase (authentication, chat)
```

## Repository contents

| Folder | Contents |
|---|---|
| `stm32/ACS_Sensor` | STM32CubeIDE firmware: ADC reading, learning, detection, UART output |
| `nanoedge/libneai_acs-sensor_8` | Library exported from NanoEdge AI Studio, with emulator and documentation |
| `esp8266/esp8266stage` | UART → MQTT gateway, internship version (Arduino) |
| `esp32/esp32stage` | The same gateway for ESP32 (Arduino) |
| `flutter_app` | Mobile app |
| `media` | Demo GIF and wiring diagram |
| `videos` | Demo videos |
| `photos` | Hardware setup and app screenshots |
| `docs` | In French: [internship report](docs/Rapport_de_stage_PredicTech.pdf), [defence slides](docs/Presentation_Soutenance_PredicTech.pdf), [short presentation](docs/Presentation_Courte_PredicTech.pdf) (ESP32 version, with Ala Toumi) |

## Videos

- [Prototype demo](videos/demonstration_courte.mp4) (1 min 05): from the sensor to the app
- [NanoEdge AI validation with the Serial Emulator](videos/validation_nanoedge_serial_emulator.mp4)

## Wiring

![Wiring diagram](media/cablage.png)

- `PA1` must not exceed 3.3 V. The ACS712 runs on 5 V: add a voltage divider on its output and adapt the conversion in `main.c`.
- On the ESP8266, `RX` is shared with USB: **unplug the PA2 → RX wire while uploading**. This is not needed with the ESP32 on `GPIO16`.

![STM32, ESP8266 and potentiometer](photos/montage_stm32_esp8266.jpg)

## Getting started

### 1. STM32

1. STM32CubeIDE: *File > Import > Existing Projects into Workspace*, select `stm32/ACS_Sensor`.
2. Build, then flash the STM32F407 Discovery board.
3. Press the blue button (`PA0`) to start learning, while keeping a normal current.

| LED | Meaning |
|---|---|
| Blue (PD15) | Learning |
| Green (PD12) | Normal |
| Orange (PD13) | Anomaly (similarity < 80%) |
| Red (PD14) | Initialisation error |

Frame sent: `NOMINAL|2.62|100` or `ANOMALY|4.10|45` (state, current in A, similarity in %).

### 2. Wi-Fi gateway: ESP8266 or ESP32

Both versions publish the same messages, so the STM32 firmware and the app stay the same.

| | ESP8266 | ESP32 |
|---|---|---|
| Sketch | `esp8266stage.ino` | `esp32stage.ino` |
| Arduino board package | `esp8266` | `esp32` (tested with 2.0.17) |
| Board | NodeMCU 1.0 (ESP-12E Module) | ESP32 Dev Module |
| STM32 `PA2` goes to | `RX` (GPIO3) | `GPIO16` |

Install the **PubSubClient** library, fill in the `YOUR_...` values at the top of the sketch, then upload.

| MQTT topic | Purpose |
|---|---|
| `iot/moteur/status` | State, current and similarity |
| `iot/moteur/alerte` | Message sent when an anomaly is detected |
| `iot/moteur/ping` | Gateway connected |

### 3. Flutter app

```
cd flutter_app
flutter pub get
flutter run
```

## Credentials to configure

No password is published in this repository. Values to replace:

| Value | File |
|---|---|
| `YOUR_WIFI_SSID`, `YOUR_WIFI_PASSWORD` | `esp8266stage.ino` or `esp32stage.ino` |
| `YOUR_CLUSTER`, `YOUR_HIVEMQ_USER`, `YOUR_HIVEMQ_PASSWORD` | `esp8266stage.ino` or `esp32stage.ino`, and `flutter_app/lib/core/providers/sensor_provider.dart` |
| `YOUR_ADMIN_PASSWORD` | `flutter_app/lib/core/providers/auth_provider.dart` |

The Firebase keys in the app are client keys: data access is controlled by the Firebase rules.

## Prototype limits

- Tests use a potentiometer that simulates the current sensor.
- The ESP8266 and ESP32 use `setInsecure()`: the link is encrypted, but the broker's certificate is not verified.

## Screenshots

| Dashboard | Alerts | Administration |
|---|---|---|
| ![](photos/app_dashboard.png) | ![](photos/app_alertes.png) | ![](photos/app_admin.png) |

## License

The code of this project is under the [MIT License](LICENSE). It does not cover third-party components, which keep their own licenses: the NanoEdge AI library (`nanoedge/`, `stm32/ACS_Sensor/NanoEdgeAI/`) and the STM32 HAL/CMSIS drivers (`stm32/ACS_Sensor/Drivers/`). It does not cover the documents in `docs/` either.

## Author

Seif El Islam Elanes
