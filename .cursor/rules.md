# 🧭 CURSOR RULES v3

## ENGINEERING CALCULATOR

### *(Architecture-driven, with diagrams)*

---

## 0️⃣ PROJECT MISSION

```text
This project is a professional engineering calculator.

Correct math, correct physics, and clean architecture
are more important than speed of implementation.

Any generated code MUST respect the architecture below.
```

---

## 1️⃣ GLOBAL ARCHITECTURE (NON-NEGOTIABLE)

### 🏗️ LAYERED ARCHITECTURE

```
┌───────────────────────────┐
│           UI              │
│  Widgets, Keyboard, View  │
└────────────▲──────────────┘
             │ events only
┌────────────┴──────────────┐
│        Routing / Policy   │
│  Button routing, UI rules │
└────────────▲──────────────┘
             │ typed calls
┌────────────┴──────────────┐
│        Controller         │
│  Expression building      │
│  Drafts, Memory, Units    │
└────────────▲──────────────┘
             │ pure data
┌────────────┴──────────────┐
│        Engine             │
│  Tokens, calculate(), RPN │
└────────────▲──────────────┘
             │ domain only
┌────────────┴──────────────┐
│        Domain              │
│  Units, Physics, Policies │
└───────────────────────────┘
```

### ❗ ABSOLUTE RULE

```text
Dependencies are ONE-WAY (top → bottom).

Lower layers MUST NOT:
- import UI
- know about widgets
- know about button labels
```

---

## 2️⃣ RESPONSIBILITY MATRIX

| Layer      | MUST DO                   | MUST NOT DO          |
| ---------- | ------------------------- | -------------------- |
| UI         | Render, disable buttons   | Math, units, physics |
| Routing    | Decide action by type     | Inspect text         |
| Controller | Build tokens, apply units | Evaluate expressions |
| Engine     | Calculate tokens          | UI, units, memory    |
| Domain     | Define physics rules      | Access controller    |

---

## 3️⃣ TOKENS & ENGINE (CORE)

### 📦 Token Model

```
CalcToken
 ├─ NumberToken(double)
 ├─ OperatorToken(+ − × ÷)
 ├─ LeftParenToken
 └─ RightParenToken
```

### ❌ BAD

```dart
String expression = "2+3*4";
```

```dart
if (expression.contains("÷")) { ... }
```

### ✅ GOOD

```dart
tokens = [
  NumberToken(2),
  OperatorToken(add),
  NumberToken(3),
  OperatorToken(multiply),
  NumberToken(4),
];
```

---

## 4️⃣ calculate() — SACRED FUNCTION

### 🔒 CONTRACT

```text
calculate() MUST:
- Work only with tokens
- Return double (base value)
- Be deterministic and pure
```

### ❌ BAD

```dart
double calculate() {
  if (display.contains("°C")) { ... }
}
```

### ✅ GOOD

```dart
double calculate() {
  final rpn = toRpn(tokens);
  return evalRpn(rpn);
}
```

---

## 5️⃣ UNARY FUNCTIONS (1/x, √, %, +/-)

### DATA FLOW

```
NumberToken
   ↓ applyUnary()
NumberToken
```

### ❌ BAD

```dart
tokens.add(UnaryToken("√"));
```

### ✅ GOOD

```dart
applyUnary(UnaryOp.sqrt);
```

---

## 6️⃣ UNITS ARCHITECTURE

### 🧱 UNIT TRANSFORMS

```
Unit
 ├─ LinearUnit   (× factor)
 └─ AffineUnit   (× a + b)  ← temperature
```

### DATA FLOW

```
Number (base)
   ↓ UnitOperation
Converted Number
```

### ❌ BAD

```dart
if (unit == "mm") value *= 0.001;
```

### ✅ GOOD

```dart
UnitOperation(from: meter, to: millimeter).apply(value);
```

---

## 7️⃣ TEMPERATURE PHYSICS (CRITICAL)

### 🔥 ABSOLUTE vs DELTA

```
Absolute Temperature (°C, °F, K)
  └─ AffineUnit

Temperature Delta (Δ°C, Δ°F)
  └─ LinearUnit
```

### RULES

```text
Absolute temperatures:
- ❌ cannot be added or multiplied
- ✅ can be subtracted → ΔT

UI MUST disable invalid operations.
```

### ❌ BAD

```dart
20 + 10 // °C
```

### ✅ GOOD

```dart
T1 - T2 = ΔT
```

---

## 8️⃣ MEMORY STACK (ISOLATED)

### DATA FLOW

```
calculate()
   ↓
result (base)
   ↓
MemoryRegister
```

### ❌ BAD

```dart
tokens.add(NumberToken(memory));
```

### ✅ GOOD

```dart
memory.add(currentValue);
memory.recall() → insert NumberToken
```

---

## 9️⃣ BUTTON ROUTING (NO TEXT LOGIC)

### ROUTING DIAGRAM

```
Button
  ↓ (kind)
Router
  ↓
Controller method
```

### ❌ BAD

```dart
if (text == "÷") { ... }
```

### ✅ GOOD

```dart
switch (button.kind) {
  case operator:
    handleOperator(...)
}
```

---

## 🔟 UI RULES (DUMB UI)

### UI MAY

* Disable buttons
* Show errors
* Format output

### UI MUST NOT

* Do math
* Convert units
* Enforce physics

### ❌ BAD

```dart
if (value < 0) value = 0;
```

### ✅ GOOD

```dart
enabled = isOperatorAllowed(op, context);
```

---

## 1️⃣1️⃣ TESTING PYRAMID

```
          UI tests
       Controller tests
   Property-based math tests
Unit tests (engine & domain)
```

### REQUIRED

```text
- calculate() unit tests
- Property tests for math invariants
- Unit conversion tests
- Temperature physics tests
```

---

## 1️⃣2️⃣ RED FLAGS (STOP GENERATION)

Cursor MUST STOP if about to generate:

```text
- Regex math
- String expressions
- Units inside calculate()
- Snake_case variables
- UI math logic
- Silent physics corrections
```

---

## 🧠 CORE PHILOSOPHY

```text
Math must be correct.
Physics must be explicit.
Architecture must be enforced.
UI must be stupid.
```

---

## 🏁 FINAL STATUS

If Cursor follows **v3 rules**, the project is:

* architecturally stable
* physically correct
* testable
* extensible (HVAC, psychrometrics, energy)

This is **engineering-grade software**, not a demo calculator.

---

## 📌 QUICK REFERENCE

### Naming Conventions

```text
Variables: camelCase (valueResult, not value_result)
Classes: PascalCase
Enums: PascalCase with camelCase values
```

### Architecture Flow

```
User Input → UI → Routing → Controller → Engine → Domain
```

### Token Flow

```
Input → Tokens → RPN → Evaluation → Base Value
```

### Unit Flow

```
Base Value → UnitTransform → Display Value
```

### Memory Flow

```
Current Value → MemoryRegister → Base Value (stored)
```

---

## 🔍 CHECKLIST BEFORE GENERATING CODE

- [ ] Architecture layer respected (one-way dependencies)
- [ ] All variables use camelCase (not snake_case)
- [ ] Math uses tokens (not strings)
- [ ] calculate() is pure (no UI, no units, no side effects)
- [ ] Unary functions don't enter tokens
- [ ] Units use transform objects
- [ ] Temperature operations are validated
- [ ] Memory stores base values only
- [ ] Button routing uses button type (not text)
- [ ] UI doesn't perform calculations
- [ ] Tests are included
