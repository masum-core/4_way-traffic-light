# 4-Way Traffic Light Controller using Verilog HDL

A Moore FSM-based traffic light controller for a 4-way intersection — North, South, East and West.

North and South move together, then East and West move together. One direction is never green while the other is green.

## How it works

The controller has 4 states and repeats them in a loop:

```
NS_G  ->  NS_Y  ->  EW_G  ->  EW_Y  ->  NS_G ...
```

| State | N light | S light | E light | W light | Time |
|-------|---------|---------|---------|---------|------|
| `NS_G` | Green | Green | Red | Red | 5 sec |
| `NS_Y` | Yellow | Yellow | Red | Red | 2 sec |
| `EW_G` | Red | Red | Green | Green | 5 sec |
| `EW_Y` | Red | Red | Yellow | Yellow | 2 sec |

One full cycle = **14 seconds** (5 + 2 + 5 + 2).

## Timing

Designed for a **100 MHz clock**.

| Delay | Cycles | Time |
|-------|--------|------|
| Green | 500,000,000 | 5 sec |
| Yellow | 200,000,000 | 2 sec |

Change the timing in `traffic_light_4way.v`:

```verilog
parameter GREEN_DELAY  = 500_000_000; // 5 sec
parameter YELLOW_DELAY = 200_000_000; // 2 sec
```

## Light encoding

Each direction uses 3 bits: `[2] = Red, [1] = Green, [0] = Yellow`.

| Light | Code |
|-------|------|
| Red | `3'b100` |
| Green | `3'b010` |
| Yellow | `3'b001` |

Only one bit is on at a time for a direction, so a light is never red and green together.

## Ports

| Port | Direction | Description |
|------|-----------|-------------|
| `clk` | Input | 100 MHz clock |
| `rst` | Input | Active-high reset, starts at `NS_G` |
| `N_light` | Output `[2:0]` | North light |
| `S_light` | Output `[2:0]` | South light |
| `E_light` | Output `[2:0]` | East light |
| `W_light` | Output `[2:0]` | West light |

Hold `rst = 1` for a few clocks at the start, then set it to `0`.

## Files

```
traffic-light-controller/
├── traffic_light_4way.v       # Main design, Moore FSM
├── tb_traffic_light_4way.v    # Testbench (small delays for fast simulation)
└── README.md
```

## Simulation

### Icarus Verilog

```bash
iverilog -o sim.out traffic_light_4way.v tb_traffic_light_4way.v
vvp sim.out
```

The testbench overrides the delays to 5 and 2 cycles, so the full cycle runs in a few hundred ns. For real timing, remove the parameter override in the testbench.

### Vivado / ModelSim

1. Add `traffic_light_4way.v` as a design source.
2. Add `tb_traffic_light_4way.v` as a simulation source.
3. Run behavioral simulation and check `N_light`, `S_light`, `E_light`, `W_light`.

## Verified

- Sequence checked in simulation: `NS_G -> NS_Y -> EW_G -> EW_Y -> NS_G`
- No conflicting green signals — N/S and E/W are never green at the same time.
- Reset starts the controller cleanly at `NS_G`, with no `X` state.

## Tools

- Verilog HDL
- Icarus Verilog / Vivado
- 100 MHz clock, Artix-7 friendly

## Author

**Shaurya Vardhan Singh** — B.Tech ECE, KIET Group of Institutions, Ghaziabad
