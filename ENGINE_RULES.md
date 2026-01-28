# ENGINE RULES (Single Source of Truth)

This file defines non-negotiable invariants of CalculatorEngine.

If code violates this file — code is wrong.

> **Behavioral Reference:**  
> This engine implements calculations based on Pipe Trades Pro™ (Model 4095) behavioral contracts.  
> See [`contracts/behavioral.yaml`](contracts/behavioral.yaml) for formal behavioral rules extracted from the original manual.

---

## Invariants

1. Engine MUST always return CalculationResult
   - success OR failure
   - never null
   - never throw

2. Engine MUST NOT return NaN or Infinity
   - neither in main result
   - nor in derived values

3. Engine operates in SI units ONLY
   - input parameters
   - output value
   - derived values

4. Derived values are explanations ONLY
   - they MUST NOT affect calculation result
   - they MUST NOT be used as inputs

5. Engine MUST be deterministic
   - same input → same output
   - no time, random, global state

---

## Forbidden

- throw Exception
- implicit error handling
- side effects (IO, logs, state mutation)
- accessing UI / WM / State
- using units other than SI

---

## Required

- explicit validation
- explicit error codes
- test-first changes
- contract tests must exist for every invariant

---

## LLM RULE

LLM must:
- read this file before coding
- reject any change violating these rules
- prefer failing loudly over guessing

If unsure — ASK.

---

## WM ↔ Engine Invariant

- Engine.calculate() may only be called by Execution Layer
- WM may only emit CALCULATE effect
- Equals intent produces exactly one CALCULATE effect
- No calculation without EQUALS intent
- One EQUALS = exactly one engine.calculate() call

See contracts/wm_engine_causal.yaml for full contract.

---

## WM ↔ Display Invariant

- WM never renders UI
- WM never formats strings
- WM emits display intents only
- Each calculation updates main display exactly once
- Derived values are secondary only
- Error clears derived values

See contracts/wm_display_causal.yaml for full contract.

---

## Cross-Layer Invariant

User-visible result is a pure projection of Engine output.
No layer is allowed to alter its numeric meaning.

**Formal formula:**
```
DisplayedValue = format(
  UnitConversion.fromSI(
    EngineResult.valueSI,
    State.resultUnit
  )
)
```

**Rules:**
- Displayed value equals engine output after unit conversion
- No additional math in WM or UI after engine
- Display unit defined by state only
- No recomputation of result
- Formatting only after conversion

See contracts/cross_layer_display.yaml for full contract.

---

## UX Guards (Visual Invariants)

UX-Guards защищают визуальные инварианты от случайных изменений в UI.

### UX-1: Main Display Invariant

- Main содержит **ровно одно** числовое значение
- Main **не содержит** контекст (Material, Size, Pipe)
- Main **не содержит** derived значения (Re, f, Regime)

### UX-2: Context Isolation

- Pipe / Input отображаются **только** в Context зоне
- Context **никогда не попадает** в Main

### UX-3: Derived Isolation

- Re / Regime / f отображаются **только** в Derived зоне
- Derived значения read-only
- Derived **никогда не попадают** в Main

### UX-4: Conv Indicator Lifecycle

- Индикатор конвертации виден когда `isConversionMode = true`
- Индикатор не влияет на Main результат
- Индикатор отделён от отображения единиц

### UX-5: Visual Priority

- Main визуально доминирует над Context и Derived
- Main имеет наибольший размер шрифта
- Context и Derived имеют схожий визуальный вес

### LLM RULE for UX

If your change affects display or UI structure:
- ensure all UX-guards still pass
- if not, refuse the patch
- UX-guards are in `test/ux_guards/`

See `test/ux_guards/` for full test suite.

