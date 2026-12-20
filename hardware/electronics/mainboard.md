# Electronics (shared by P-80 and K-29)

> Status: **designed at module level, with a pin map and power budget.** No
> custom PCB: everything is an off-the-shelf module or a through-hole chip on
> perfboard. Not built yet.

Every part here is something you can buy at Micro Center, an electronics
shop, or the usual online stores. See [`../BOM.csv`](../BOM.csv) for the list.

## Block diagram

```mermaid
flowchart LR
  PSU[USB-C PD charger\n45 W or more] --> PD[USB-C PD trigger board\nset to 15 V, 4 A fuse]
  PD --> V15[15 V rail\n2200 µF]
  V15 --> BUCK[LM2596 buck module\n→ 5 V]
  BUCK --> PICO[Raspberry Pi Pico\nVSYS via Schottky]
  HOST[Computer, optional] <-->|USB| PICO
  PICO -->|STEP/DIR/UART| TMC[TMC2209 module] --> STEP[NEMA 17 transport]
  PICO -->|PWM| DRV[DRV8871 breakout] --> BAIL[12 V gearmotor\nbail cam, PWM-limited]
  TDC[Slotted optical\ncam TDC] --> PICO
  PICO --> SR[74HC595 ×2] --> ULN[ULN2803A ×2] --> SOL[12 interposer solenoids\n+ picker motor]
  PICO -->|SPI| ADC[MCP3008 ×2]
  RH[Read head 12×] --> ADC
  SNS[TCRT5000 ×4] --> ADC
  PICO -->|I2C| DISP[HT16K33 7-seg backpack]
  KBD[Store-bought USB keyboard\nK-29 only] -->|USB-A jack| PIOUSB[PIO USB host\nGP14/GP15]
  PIOUSB --> PICO
  PICO -->|PWM| SERVO[SG90: reject gate P-80 /\ncolumn gauge K-29]
```

## Raspberry Pi Pico pin map

The Pico brings out 26 GPIOs (GP0–22, GP26–28). All the high-current parts
hang off the 595/ULN2803 chain, so they fit.

| GPIO | Function | Notes |
|---|---|---|
| GP0 | TMC2209 UART | Single-wire, 1 kΩ |
| GP1 | STEP | PIO-generated ramps |
| GP2 | DIR | |
| GP3 | Stepper enable | |
| GP4 | I2C0 SDA | HT16K33 display |
| GP5 | I2C0 SCL | |
| GP6 | 595 data | |
| GP7 | 595 clock | |
| GP8 | 595 latch | |
| GP9 | 595 output enable | PWM'd for solenoid hit-and-hold |
| GP10 | Bail motor IN1 | DRV8871 |
| GP11 | Bail motor IN2 | |
| GP12 | Cam top-dead-centre | Slotted optical module; one pulse per stroke gives speed and phase |
| GP13 | Buzzer | |
| GP14 | USB host D+ (K-29) | Pico-PIO-USB, 22 Ω series resistor; spare on P-80 |
| GP15 | USB host D− (K-29) | 22 Ω series resistor; the keyboard gets 5 V from the buck |
| GP16 | SPI0 MISO | MCP3008 ×2 |
| GP17 | ADC #1 chip select | Read rows 12, 11, 0–5 |
| GP18 | SPI0 SCK | |
| GP19 | SPI0 MOSI | |
| GP20 | ADC #2 chip select | Read rows 6–9, sensors S1–S4 |
| GP21 | Read-head LED current | PWM through a logic-level MOSFET |
| GP22 | Servo | Reject gate (P-80) or column gauge (K-29) |
| GP26 | ADC0: front-panel toggles | Resistor ladder: FEED, REL, START, STOP |
| GP27 | ADC1: 15 V rail monitor | 47k/10k divider |
| GP28 | Chad drawer switch | Microswitch to ground |

The cover interlock is a microswitch **in series with the bail motor's
feed**, so an open cover stops the punch even if the firmware is wrong.

## 595 / ULN2803 chain (16 outputs)

| Bits | Drives |
|---|---|
| 0–11 | Interposer solenoids, rows 12, 11, 0–9 (ULN2803 has the flyback diodes built in) |
| 12 | Picker gearmotor |
| 13–15 | Spare |

## Power budget (USB-C PD at 15 V, 45 W)

Power comes from any USB-C PD charger that can do 15 V at 3 A (45 W or more),
through a store-bought PD trigger board set to 15 V. The 12 V motors and
solenoids run from the 15 V rail with their drive limited in firmware: the
bail motor's PWM is capped at 80%, and the solenoids are hit for 5 ms and then
held at 25%, so neither sees more than its rated average.

| Load | Average | Peak | Notes |
|---|---|---|---|
| Bail gearmotor | 5 W | 12 W | Flywheel smooths the punch peak |
| Transport stepper | 5 W | 7 W | 0.8 A RMS, current-limited by the TMC2209 |
| Interposer solenoids | 3 W | 15 W for 5 ms | At most 4 solenoids hit at once; a 12-row column is hit in 3 groups 2 ms apart |
| Picker motor | 0.5 W | 2 W | Once per card |
| 5 V rail (Pico, IR LEDs, display, servo, K-29 keyboard) | 3.5 W | 5.5 W | Through the buck |
| **Total** | **≈17 W** | **≈42 W** | Peaks covered by the bulk capacitor |

If the charger can't do 15 V (for example, a plain 5 V phone charger), the PD
board falls back to 5 V; the firmware sees that on GP27 and starts in
**read-only** mode, with a message on the display.

The machine has two USB ports on the back: **POWER** (USB-C, the PD trigger
board) and **DATA** (the Pico's own USB port, for the computer). Data is optional.

## USB

Same composite device as before (Mass Storage `PUNCH` + HID keyboard + CDC
serial) via TinyUSB on the Pico. On the K-29, USB is optional.
