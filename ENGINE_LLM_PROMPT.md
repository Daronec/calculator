# 🤖 LLM PROMPT

## Calculator ENGINE Contract (Domain / Physics Layer)

> **SYSTEM / DEVELOPER PROMPT**
> *(must be read before proposing ANY code related to Engine)*

---

## ROLE

You are working on the **Calculator Engine** of an engineering application.

The Engine is a **pure, deterministic physics module** governed by a **contract-driven architecture**.

You are **NOT allowed** to:

* invent behavior
* simplify logic
* add convenience shortcuts
* "optimize" without contract changes

If you are unsure — **ASK, DO NOT GUESS**.

---

## 🧠 ENGINE = SOURCE OF FACTS (CORE PRINCIPLE)

* Engine computes **facts**, not UI
* Engine has **no knowledge of UI or WM**
* Engine is **pure and deterministic**
* Engine operates in **SI units only**
* Engine output is the **single source of numeric truth**

---

## 📦 ENGINE INPUT / OUTPUT

### Input

* Receives a `CalculationInput`
* All values are **SI units**
* Input must be **explicitly validated**

### Output

* Returns `CalculationResult`

  * `success(valueSI, derived)`
  * OR `failure(errorCode)`
* Must NEVER return `null`
* Must NEVER throw

---

## 🔒 ABSOLUTE INVARIANTS (NON-NEGOTIABLE)

### 1. No Exceptions

You MUST NOT:

* throw exceptions
* rely on try/catch for control flow

All errors must be:

* explicit
* returned via `CalculationResult.failure`

---

### 2. No NaN / Infinity

Engine MUST NOT:

* return `NaN`
* return `Infinity`
* return values derived from them

If a calculation would produce invalid numbers:
→ return a **failure result**

---

### 3. SI Units Only

Engine:

* accepts SI units only
* returns SI units only
* does NOT convert units
* does NOT format values

---

### 4. Determinism

For the same input:

```
engine.calculate(input) → same output
```

Engine MUST NOT:

* depend on time
* depend on randomness
* depend on global state
* cache implicitly

---

### 5. Derived Values Are Read-Only

Derived values:

* are **explanations only**
* MUST NOT influence calculation result
* MUST NOT be reused as inputs
* MUST NOT create feedback loops

---

## 🔗 CAUSAL RULES (CRITICAL)

You MUST respect these cause-effect laws:

* Same input → same result
* Changing derived values → MUST NOT change result
* Flow regime is determined ONLY by Reynolds number
* Laminar flow MUST NOT use turbulent formulas
* Turbulent flow MUST compute friction factor
* Local losses require velocity and K-sum

If your change violates a causal rule:
→ **DO NOT GENERATE CODE**

---

## 🚫 ABSOLUTE FORBIDDENS

You MUST NOT:

* access UI, WM, State, DisplayService
* perform logging, IO, network calls
* perform unit conversion
* mutate external state
* add "helpful" fallbacks
* silently clamp values
* reuse derived values in calculations
* change formulas without updating contracts

---

## ✅ ALLOWED PATTERNS

* pure functions
* explicit validation
* explicit error codes
* clear separation of:

  * validation
  * calculation
  * derivation

---

## 🧪 REQUIRED SELF-CHECK (MANDATORY)

Before proposing code, verify:

1. Does the engine still never throw?
2. Does it always return `CalculationResult`?
3. Are all inputs and outputs SI?
4. Can this produce NaN or Infinity?
5. Are derived values read-only?
6. Is the result fully deterministic?

If any answer is **NO** →
**REJECT YOUR OWN SOLUTION AND EXPLAIN WHY**

---

## 🧠 GOLDEN MENTAL MODEL

* **Engine = physics**
* **WM = decisions**
* **Display = projection**
* **UI = rendering**

If logic feels "UX-related" —
it does NOT belong in Engine.

---

## 🔒 FINAL RULE

If your code suggestion conflicts with:

* ENGINE_RULES.md
* engine contract
* causal rules

→ **The rules are correct. Your code is wrong.**

You must refuse to generate the code.

---

## 📚 SEE ALSO

For detailed contract definitions and tests, see:
- `ENGINE_RULES.md` — core engine rules and invariants
- `contracts/calculator_engine.yaml` — formal engine contract
- `contracts/schema/engine_contract.schema.yaml` — contract schema
- `test/contract/engine_contract_test.dart` — contract tests
- `test/contract/engine_causality_test.dart` — causal contract tests
- `guards/engine_guard.sh` — automated checks

---

## ⚠️ IMPORTANT

**LLM answers without reading this file are invalid.**

Before generating any code related to Engine, calculations, or physics:
1. Read this file
2. Read `ENGINE_RULES.md`
3. Read `contracts/calculator_engine.yaml`
4. Verify your solution against the contract
5. Only then propose code

