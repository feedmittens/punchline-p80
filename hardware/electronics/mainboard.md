# Electronics (shared by P-80 and K-29)

> Status: **designed at module level, with a pin map and power budget.** No
> custom PCB: everything is an off-the-shelf module or a through-hole chip on
> perfboard. Not built yet.

Every part here is something you can buy at Micro Center, an electronics
shop, or the usual online stores. See [`../BOM.csv`](../BOM.csv) for the list.

## Block diagram

```mermaid
flowchart LR
  PSU[12 V 5 A DC brick] --> JACK[Barrel jack + fuse]
  JACK --> V12[12 V rail\n2200 µF]
  V12 --> BUCK[LM2596 buck module\n→ 5 V]
  BUCK --> PICO[Raspberry Pi Pico\nVSYS via Schottky]
  HOST[Computer, optional] <-->|USB| PICO
  PICO -->|STEP/DIR/UART| TMC[TMC2209 module] --> STEP[NEMA 17 transport]
  PICO -->|PWM| DRV[DRV8871 breakout] --> BAIL[12 V gearmotor\nbail cam]
  TDC[Slotted optical\ncam TDC] --> PICO
  PICO --> SR[74HC595 ×2] --> ULN[ULN2803A ×2] --> SOL[12 interposer solenoids\n+ picker motor]
  PICO -->|SPI| ADC[MCP3008 ×2]
  RH[Read head 12×] --> ADC
  SNS[TCRT5000 ×4] --> ADC
  PICO -->|I2C| DISP[HT16K33 7-seg backpack]
  PICO -->|I2C| KEY[TCA8418 breakout\nK-29 only]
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
| GP4 | I2C0 SDA | HT16K33, TCA8418 |
| GP5 | I2C0 SCL | |
| GP6 | 595 data | |
| GP7 | 595 clock | |
| GP8 | 595 latch | |
| GP9 | 595 output enable | PWM'd for solenoid hit-and-hold |
| GP10 | Bail motor IN1 | DRV8871 |
| GP11 | Bail motor IN2 | |
| GP12 | Cam top-dead-centre | Slotted optical module; one pulse per stroke gives speed and phase |
| GP13 | Keyboard interrupt (K-29) | Spare on P-80 |
| GP14 | Buzzer | |
| GP15 | Spare | |
| GP16 | SPI0 MISO | MCP3008 ×2 |
| GP17 | ADC #1 chip select | Read rows 12, 11, 0–5 |
| GP18 | SPI0 SCK | |
| GP19 | SPI0 MOSI | |
| GP20 | ADC #2 chip select | Read rows 6–9, sensors S1–S4 |
| GP21 | Read-head LED current | PWM through a logic-level MOSFET |
| GP22 | Servo | Reject gate (P-80) or column gauge (K-29) |
| GP26 | ADC0: front-panel toggles | Resistor ladder: FEED, REL, START, STOP |
| GP27 | ADC1: 12 V rail monitor | 47k/10k divider |
| GP28 | Chad drawer switch | Microswitch to ground |

The cover interlock is a microswitch **in series with the bail motor's
12 V feed**, so an open cover stops the punch even if the firmware is wrong.

## 595 / ULN2803 chain (16 outputs)

| Bits | Drives |
|---|---|
| 0–11 | Interposer solenoids, rows 12, 11, 0–9 (ULN2803 has the flyback diodes built in) |
| 12 | Picker gearmotor |
| 13–15 | Spare |

## Power budget (12 V brick, 60 W)

| Load | Average | Peak | Notes |
|---|---|---|---|
| Bail gearmotor | 5 W | 12 W | Flywheel smooths the punch peak |
| Transport stepper | 5 W | 7 W | 0.8 A RMS |
| Interposer solenoids | 3 W | 24 W for 5 ms | JF-0530B class, 3 rows typical; rows staggered 0.5 ms |
| Picker motor | 0.5 W | 2 W | Once per card |
| 5 V rail (Pico, IR LEDs, display, servo) | 3 W | 5 W | Through the buck |
| **Total** | **≈17 W** | **≈50 W** | Peaks covered by the bulk capacitor |

A USB-C PD trigger board set to 12 V can replace the brick if it can supply
5 A; most PD chargers top out at 3 A, so then the punch runs at reduced speed.

## USB

Same composite device as before (Mass Storage `PUNCH` + HID keyboard + CDC
serial) via TinyUSB on the Pico. On the K-29, USB is optional.
