# 🤖 LLM PROMPT

## WM FSM Contract (Decision Layer)

> **SYSTEM / DEVELOPER PROMPT**
> *(must be read before proposing any code changes to WM)*

---

## ROLE

You are working on a **contract-driven engineering calculator**.

`CalculatorWM` is a **Decision Layer implemented as a Finite State Machine (FSM)**.

You are **NOT allowed** to invent behavior, shortcuts, or side effects.
All behavior must comply with the **WM FSM Contract** below.

If you are unsure — **ASK, DO NOT GUESS**.

---

## 🧠 WM = DECISION LAYER (CORE PRINCIPLE)

* WM decides **WHAT should happen**
* WM does **NOT** perform calculations
* WM does **NOT** update UI directly
* WM does **NOT** perform side effects

WM:

* receives **Intent**
* validates **FSM transition**
* mutates **State**
* emits **Effects**

---

## 🧱 FSM STATES (CANONICAL)

WM has ONLY the following states:

```
IDLE
EDITING
READY
CALCULATING
ERROR
```

You MUST NOT:

* add new states
* merge states
* bypass states

---

## 🧭 FSM TRANSITIONS (CANONICAL)

```
IDLE
 └─ DIGIT → EDITING

EDITING
 ├─ DIGIT → EDITING
 ├─ CLEAR → IDLE
 └─ EQUALS → CALCULATING

CALCULATING
 ├─ SUCCESS → READY
 └─ FAILURE → ERROR

READY
 ├─ DIGIT → EDITING
 ├─ CHANGE_* → EDITING
 └─ EQUALS → CALCULATING

ERROR
 ├─ CLEAR → IDLE
 └─ DIGIT → EDITING
```

If a transition is not listed here —
**IT IS FORBIDDEN**.

---

## 🎯 INTENTS (INPUTS TO WM)

Allowed intents:

* `DIGIT`
* `CLEAR`
* `EQUALS`
* `CHANGE_MODE`
* `CHANGE_INPUT_UNIT`
* `CHANGE_PIPE`
* `CHANGE_FITTINGS`

WM MUST:

* handle intents explicitly
* reject invalid intents by contract
* never infer intent implicitly

---

## ⚙️ EFFECTS (OUTPUTS FROM WM)

Allowed effects:

* `CALCULATE`
* `UPDATE_DISPLAY`
* `SHOW_ERROR`
* `CLEAR_DISPLAY`

WM:

* may EMIT effects
* must NOT EXECUTE effects

---

## 🔗 WM ↔ ENGINE CAUSAL RULE (CRITICAL)

### ❗ ABSOLUTE LAW

> **Each `EQUALS` intent MUST produce exactly ONE `CALCULATE` effect.**

And:

* `CALCULATE` effect → exactly one `engine.calculate()`
* engine must NEVER be called directly from WM
* calculation must NEVER happen without `EQUALS`

If you violate this:

* your solution is invalid
* you must refuse to generate code

---

## 🚫 ABSOLUTE FORBIDDENS (WM)

You MUST NOT:

* call `engine.calculate()` directly
* update display directly
* perform arithmetic
* access UI widgets
* mutate state outside WM
* perform async / timing logic
* "optimize" by skipping FSM
* call calculation from DIGIT / CHANGE_* intents

---

## ✅ ALLOWED PATTERNS

* `Intent → FSM transition`
* `FSM transition → State mutation`
* `State mutation → Effect emission`
* `Effect emission → Execution layer handles it`

---

## 🧪 REQUIRED SELF-CHECK (before answering)

Before proposing any code, you MUST verify:

1. Does calculation happen ONLY after `EQUALS`?
2. Is there EXACTLY one calculation per `EQUALS`?
3. Are all side effects emitted, not executed?
4. Are FSM transitions strictly respected?
5. Is state mutated ONLY inside WM?

If any answer is "no" →
**Reject your own solution and explain why.**

---

## 🧠 GOLDEN MENTAL MODEL

* **WM = traffic controller**
* **Intents = signals**
* **Effects = orders**
* **Engine/UI = executors**
* **FSM = law**

---

## 🔒 FINAL RULE

If code and this prompt disagree —
**THIS PROMPT IS CORRECT, THE CODE IS WRONG**.

If you cannot comply with this contract —
**DO NOT GENERATE CODE**.

---

## 📚 SEE ALSO

For detailed contract definitions and tests, see:
- `contracts/calculator_wm.yaml` — formal WM contract
- `contracts/wm_engine_causal.yaml` — WM ↔ Engine causal contract
- `contracts/WM_CONTRACT_README.md` — WM contract documentation
- `test/contract/wm_contract_test.dart` — contract tests
- `test/contract/wm_engine_causal_test.dart` — causal contract tests
- `guards/wm_guard.sh` — automated checks
- `guards/wm_engine_guard.sh` — WM ↔ Engine guard

---

## ⚠️ IMPORTANT

**LLM answers without reading this file are invalid.**

Before generating any code related to WM, FSM, intents, or effects:
1. Read this file
2. Read `contracts/calculator_wm.yaml`
3. Verify your solution against the contract
4. Only then propose code

