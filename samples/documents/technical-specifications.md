# Acme Corporation Technical Specifications

## Document Information

- **Document ID:** ACME-TECH-2026-001
- **Version:** 3.2
- **Classification:** Internal Use Only
- **Last Updated:** January 15, 2026
- **Author:** Acme Engineering Division

---

## Section 1: Rocket Propulsion Systems

### 1.1 Overview

Acme Corporation's rocket propulsion systems power a wide range of products including roller skates, jet packs, and personal transportation devices. This section details the technical specifications for all current propulsion systems.

### 1.2 Solid Fuel Rocket Motors

#### Model SFR-100 (Standard)

| Specification | Value |
|--------------|-------|
| Thrust | 50 lbf |
| Burn Time | 15 seconds |
| Total Impulse | 750 lbf-s |
| Propellant Mass | 2.5 kg |
| Casing Material | Aluminum 6061-T6 |
| Ignition System | Electric match |
| Operating Temperature | -20°C to 50°C |

**Propellant Composition:**
- Ammonium Perchlorate: 68%
- Aluminum Powder: 18%
- HTPB Binder: 12%
- Additives: 2%

#### Model SFR-500 (High Performance)

| Specification | Value |
|--------------|-------|
| Thrust | 250 lbf |
| Burn Time | 30 seconds |
| Total Impulse | 7,500 lbf-s |
| Propellant Mass | 15 kg |
| Casing Material | Carbon fiber composite |
| Ignition System | Redundant electric match |
| Operating Temperature | -30°C to 60°C |

### 1.3 Safety Interlocks

All Acme rocket motors include the following safety features:

1. **Arm/Safe Switch:** Physical switch preventing accidental ignition
2. **Pressure Sensor:** Monitors chamber pressure; automatic shutdown if overpressure detected
3. **Temperature Monitor:** Prevents ignition if motor temperature exceeds safe limits
4. **Orientation Sensor:** Some models include accelerometer to detect improper orientation

### 1.4 Installation Requirements

- Minimum clearance from combustible materials: 10 feet
- Fire extinguisher must be present within 25 feet
- Eye protection required during installation
- Grounding strap must be used to prevent static discharge

---

## Section 2: Magnetic Systems

### 2.1 Giant Magnet Technical Data

#### Model GM-Ultra Specifications

| Parameter | Value |
|-----------|-------|
| Magnetic Field Strength | 50,000 Gauss (5 Tesla) |
| Effective Attraction Radius | 100 feet (ferrous materials) |
| Power Consumption | 150 kW |
| Input Voltage | 220V / 440V three-phase |
| Cooling System | Liquid nitrogen |
| Core Material | Neodymium-iron-boron (NdFeB) |
| Operating Temperature | -40°C to 80°C |
| Weight | 2,500 lbs |
| Dimensions | 6' x 4' x 4' |

#### Magnetic Field Equations

The magnetic field strength B at distance r from the magnet follows:

```
B(r) = B₀ × (r₀/r)³

Where:
  B₀ = Field strength at surface (50,000 Gauss)
  r₀ = Effective radius of magnet core (0.5m)
  r = Distance from magnet center
```

#### Field Strength vs Distance Table

| Distance (feet) | Field Strength (Gauss) | Force on 100kg Iron Object |
|----------------|----------------------|---------------------------|
| 5 | 12,500 | 4,800 lbf |
| 10 | 3,125 | 1,200 lbf |
| 25 | 200 | 77 lbf |
| 50 | 25 | 9.6 lbf |
| 100 | 3.1 | 1.2 lbf |

### 2.2 Electromagnetic Interference

The GM-Ultra produces significant electromagnetic interference. Minimum safe distances:

| Device Type | Minimum Distance |
|-------------|-----------------|
| Pacemakers | 500 feet |
| Credit cards | 50 feet |
| Hard drives | 100 feet |
| CRT monitors | 75 feet |
| Mechanical watches | 25 feet |
| Compasses | 200 feet |

### 2.3 Power Requirements

**Startup Sequence:**
1. Engage cooling system (5 minutes pre-cool required)
2. Verify coolant temperature below -150°C
3. Apply excitation current gradually over 30 seconds
4. Confirm field strength via gaussmeter

**Power Consumption Profile:**
- Standby: 5 kW (cooling only)
- Ramp-up: 75 kW average
- Full operation: 150 kW
- Emergency shutdown: Regenerative braking returns ~40 kW

---

## Section 3: Dehydration Technology

### 3.1 Dehydrated Boulder Specifications

#### Dehydration Process

Acme's proprietary dehydration technology removes 99.97% of moisture from solid objects, reducing them to a fraction of their original size while preserving structural integrity.

**Process Parameters:**

| Parameter | Value |
|-----------|-------|
| Vacuum Pressure | 0.001 mbar |
| Temperature | 180°C |
| Processing Time | 72 hours per cubic meter |
| Size Reduction Factor | 15:1 |
| Mass Reduction Factor | 20:1 |

#### Rehydration Characteristics

| Time After Water Contact | Size (% of final) | Stability |
|--------------------------|-------------------|-----------|
| 0.5 seconds | 25% | Unstable |
| 1.0 seconds | 50% | Unstable |
| 2.0 seconds | 85% | Semi-stable |
| 3.0 seconds | 100% | Stable |
| 5.0+ seconds | 100% | Fully cured |

**Warning:** Objects are structurally unstable during the first 3 seconds of rehydration. Do not touch, move, or apply loads during this period.

### 3.2 Water Requirements

| Dehydrated Object Size | Water Required | Expansion Force |
|-----------------------|----------------|-----------------|
| Small (1 ft³) | 2 gallons | 500 lbf |
| Medium (8 ft³) | 15 gallons | 4,000 lbf |
| Large (27 ft³) | 50 gallons | 13,500 lbf |
| X-Large (64 ft³) | 120 gallons | 32,000 lbf |

### 3.3 Storage Requirements

Dehydrated products must be stored in:
- Humidity-controlled environment (<10% RH)
- Temperature range: 10°C to 30°C
- Away from water sources, sprinkler systems, and high humidity areas
- Original sealed packaging until ready for use

**Shelf Life:** 5 years in sealed packaging; 30 days once package is opened.

---

## Section 4: Explosive Compounds

### 4.1 TNT Specifications

#### ACME Industrial Grade TNT

| Property | Value |
|----------|-------|
| Chemical Formula | C₇H₅N₃O₆ |
| Molecular Weight | 227.13 g/mol |
| Density | 1.654 g/cm³ |
| Detonation Velocity | 6,900 m/s |
| RE Factor | 1.00 (reference) |
| Sensitivity (impact) | Low |
| Sensitivity (friction) | Low |
| Sensitivity (spark) | Low |

#### Blast Effects Table

| Quantity | Crater Diameter | Lethal Radius | Structural Damage Radius |
|----------|-----------------|---------------|-------------------------|
| 1 stick (0.5 lb) | 2 feet | 15 feet | 30 feet |
| 1 case (12 lb) | 8 feet | 50 feet | 100 feet |
| 1 pallet (240 lb) | 25 feet | 150 feet | 300 feet |

### 4.2 Fuse Specifications

#### Standard Safety Fuse

| Property | Value |
|----------|-------|
| Burn Rate | 30 seconds per foot |
| Core | Black powder |
| Waterproofing | Lacquer coating |
| Available Lengths | 1, 2, 3, 6, 12 feet |
| Ignition Method | Open flame, friction igniter |

#### Electric Detonator Specifications

| Property | Value |
|----------|-------|
| Firing Current | 0.5 A minimum |
| No-Fire Current | 0.15 A maximum |
| Series Resistance | 2.0 Ω ± 0.2 Ω |
| Lead Wire Length | 10, 25, 50, 100 feet |
| Delay Options | Instantaneous, 25ms, 50ms, 100ms |

### 4.3 Storage Requirements

Per ATF regulations and Acme safety standards:

- Store in approved Type 2 magazine
- Maintain temperature between 10°C and 30°C
- Maximum storage quantity per magazine: 1,000 lbs
- Minimum distance from inhabited buildings: 1,500 feet (for 1,000 lbs)
- Blasting caps stored separately from main charges

---

## Section 5: Portable Hole Technology

### 5.1 Theoretical Background

Acme Portable Holes utilize controlled spatial displacement to create temporary voids in solid matter. The technology is based on proprietary applications of quantum tunneling effects at macro scale.

### 5.2 Technical Specifications

| Parameter | Value |
|-----------|-------|
| Diameter | 4 feet (standard) |
| Maximum Depth | Infinite (theoretically) |
| Material | Compressed void matter |
| Activation Method | Firm pressure on any surface |
| Reusability | Up to 50 applications |
| Shelf Life | Unlimited (if stored properly) |

### 5.3 Compatibility Matrix

| Surface Type | Compatibility | Notes |
|-------------|--------------|-------|
| Concrete | Excellent | Preferred surface |
| Wood | Good | May leave residue |
| Metal | Good | Works on most alloys |
| Rock | Good | Natural or processed |
| Glass | Fair | May crack edges |
| Fabric | Poor | Hole may shift |
| Painted surfaces | Variable | Results unpredictable |
| Painted tunnels | Not compatible | Do not attempt |

### 5.4 Removal Procedure

1. Locate edge of hole (may require tactile search if poorly lit)
2. Grip edge firmly with both hands
3. Peel upward with steady, even pressure
4. Roll hole from one side to the other
5. Store flat in original packaging

**Caution:** Do not attempt to remove hole while objects or persons are inside the hole space.

---

## Section 6: Spring Mechanisms

### 6.1 Spring-Powered Shoe Specifications

#### Spring Properties

| Model | Spring Constant | Max Compression | Energy Storage | Jump Height |
|-------|-----------------|-----------------|----------------|-------------|
| SP-100 | 500 lb/in | 6 inches | 125 ft-lb | 15 feet |
| SP-300 | 1,200 lb/in | 8 inches | 320 ft-lb | 35 feet |
| SP-500 | 2,000 lb/in | 10 inches | 833 ft-lb | 50 feet |

#### Jump Height Calculation

```
h = E / (m × g)

Where:
  h = Maximum jump height
  E = Spring energy (ft-lb)
  m = User mass (slugs)
  g = Gravitational acceleration (32.2 ft/s²)
```

**Note:** Actual jump height varies based on user technique, surface hardness, and local gravity conditions.

### 6.2 Maintenance Schedule

| Component | Inspection Interval | Replacement Interval |
|-----------|--------------------|--------------------|
| Springs | Every 100 jumps | Every 1,000 jumps |
| Pivot pins | Every 50 jumps | Every 500 jumps |
| Footbed | Every 25 jumps | As needed |
| Tension adjustment | Every use | N/A |
| Safety release | Every use | Every 2 years |

### 6.3 Failure Mode Analysis

| Failure Mode | Probability | Consequence | Mitigation |
|-------------|-------------|-------------|------------|
| Spring fracture | Low | Uncontrolled descent | Regular inspection |
| Pivot failure | Very Low | Loss of control | Pre-jump check |
| Premature release | Medium | Unexpected jump | Verify lock before approach |
| Over-compression | Low | Spring damage | Built-in stops |

---

## Section 7: Quality Control

### 7.1 Testing Protocols

All Acme products undergo rigorous testing before shipment:

**Rocket Motors:**
- Static fire test: 100% of units
- X-ray inspection: 10% sample
- Pressure test: 100% of units

**Magnetic Systems:**
- Field strength verification: 100% of units
- Thermal cycling: -40°C to +80°C, 10 cycles
- Continuous operation test: 24 hours minimum

**Explosives:**
- Velocity of detonation: Batch sample
- Sensitivity testing: Batch sample
- Aging stability: Accelerated life test

### 7.2 Acceptance Criteria

| Product Category | Defect Rate (max) | Test Failure Rate (max) |
|-----------------|-------------------|------------------------|
| Rocket systems | 0.1% | 0.5% |
| Magnetic systems | 0.5% | 1.0% |
| Explosives | 0.01% | 0.1% |
| Mechanical systems | 1.0% | 2.0% |

### 7.3 Traceability

All products are traceable via:
- Serial number (laser engraved)
- Lot number (on packaging)
- Manufacturing date code
- QC inspector stamp

Records retained for minimum of:
- 10 years for explosive products
- 7 years for safety-critical items
- 5 years for standard products

---

## Section 8: Environmental Considerations

### 8.1 Material Safety

All Acme products comply with:
- REACH regulations (EU)
- TSCA (USA)
- RoHS directive (where applicable)

### 8.2 Disposal Procedures

| Product Type | Disposal Method |
|-------------|-----------------|
| Rocket motors (unfired) | Return to Acme |
| Rocket motors (fired) | Standard metal recycling |
| Magnets | Specialized rare-earth recycling |
| Explosives | Authorized disposal facility only |
| Dehydrated products | Standard landfill (if fully hydrated) |
| Portable holes | Do not dispose; return to Acme |

### 8.3 Environmental Impact

Acme is committed to reducing environmental impact:
- Carbon-neutral manufacturing by 2030
- 50% recycled materials in packaging
- Product take-back program for all categories
- Zero landfill policy for manufacturing waste

---

## Appendix A: Unit Conversions

| From | To | Multiply By |
|------|-----|-------------|
| lbf | Newtons | 4.448 |
| Gauss | Tesla | 0.0001 |
| ft-lb | Joules | 1.356 |
| PSI | kPa | 6.895 |
| °F | °C | (°F - 32) × 5/9 |

## Appendix B: Reference Documents

- ACME-SAFE-001: General Safety Guidelines
- ACME-QUAL-002: Quality Management System
- ACME-ENV-003: Environmental Management
- ACME-TRAIN-004: Operator Training Requirements
- ATF Publication 5400.7: Federal Explosives Laws and Regulations

---

*This document contains proprietary information of Acme Corporation. Unauthorized distribution is prohibited.*

*© 2026 Acme Corporation. All rights reserved.*
