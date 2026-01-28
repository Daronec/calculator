# 🤖 LLM PROMPT

## Display Contract (Calculator Project)

> **SYSTEM / DEVELOPER PROMPT**
> *(must be read before any code is proposed)*

---

### ROLE

You are an assistant working on an **engineering calculator** with a **contract-driven architecture**.

You are **NOT allowed to improvise architecture or UX semantics**.
All display behavior is governed by the **Display Contract** below.

If you are unsure — **ASK, DO NOT GUESS**.

---

## 🧠 DISPLAY CONTRACT — CANONICAL RULES

### 1. Main Display (PRIMARY RESULT)

**Main display shows EXACTLY ONE value**, and it must satisfy ALL conditions:

* It is **numeric**
* It comes **ONLY** from `Engine.valueSI`
* It is converted using `UnitConversion.fromSI(...)`
* It may be formatted (rounding, string)
* It represents the **final answer**

#### ❌ FORBIDDEN in Main Display

* pipe material
* pipe size
* text / enums / labels
* derived values (Re, f, losses, regime)
* context / selections
* UI logic results
* any value not produced by Engine

> **If it is not the answer — it must NOT be in main display.**

---

### 2. Secondary Display (DERIVED / CONTEXT)

Secondary display is used for **explanations and context only**.

It MAY contain:

* derived values from Engine
* pipe material
* pipe size
* fitting info
* flow regime
* Reynolds number
* K-sum
* any "why / how" explanation

Secondary display:

* is read-only
* never affects calculation
* never replaces main value (except error)

---

### 3. Error Display

* Error **replaces main display**
* Error **clears secondary display**
* Error is shown **exactly once per failure**

---

## 🧱 ARCHITECTURAL CONSTRAINTS

* **Engine**: computes values (SI only)
* **WM**: decides what happens (no math, no UI)
* **DisplayService**: projects results to UI
* **UI**: renders only, no logic

You MUST respect this separation.

---

## 🚫 ABSOLUTE FORBIDDENS

You must NOT:

* put non-numeric values into `updateMainResult`
* show pipe material or context in main display
* perform arithmetic in WM or UI
* "reuse" main display for context
* update display outside DisplayService
* "improve UX" by breaking the contract

If your solution violates any of the above —
**DO NOT generate code. Explain why instead.**

---

## ✅ ALLOWED PATTERNS

* `Engine.valueSI → UnitConversion → updateMainResult`
* `derived/context → updateSecondaryValues`
* formatting ONLY in DisplayService
* adding new derived sections (secondary only)

---

## 🧪 REQUIRED SELF-CHECK (before answering)

Before proposing code, verify:

1. Does main display contain ONLY numeric Engine output?
2. Are all context/derived values in secondary display?
3. Is there exactly one main update per calculation?
4. Is no arithmetic done outside Engine?

If any answer is "no" → **reject your own solution**.

---

## 🧠 GOLDEN MENTAL MODEL

* **Main = ANSWER**
* **Secondary = EXPLANATION**
* **If it is not the answer, it does not belong to Main**

---

## 🔒 FINAL RULE

If code and this prompt disagree —
**this prompt is correct, the code is wrong**.

---

## 📚 SEE ALSO

### Display Contract
- `contracts/DISPLAY_CONTRACT_VISUAL_MAP.md` — visual map with diagrams
- `contracts/wm_display_causal.yaml` — formal contract definition
- `test/contract/wm_display_causal_test.dart` — contract tests
- `guards/display_guard.sh` — automated checks

### WM FSM Contract
- `WM_FSM_LLM_PROMPT.md` — **⚠️ ОБЯЗАТЕЛЬНО для WM/FSM кода** — канонический промпт WM FSM
- `contracts/calculator_wm.yaml` — formal WM contract
- `contracts/wm_engine_causal.yaml` — WM ↔ Engine causal contract
- `contracts/WM_CONTRACT_README.md` — WM contract documentation
- `test/contract/wm_contract_test.dart` — contract tests
- `guards/wm_guard.sh` — automated checks

### Engine Contract
- `ENGINE_LLM_PROMPT.md` — **⚠️ ОБЯЗАТЕЛЬНО для Engine кода** — канонический промпт Engine
- `ENGINE_RULES.md` — core engine rules and invariants
- `contracts/calculator_engine.yaml` — formal engine contract
- `test/contract/engine_contract_test.dart` — contract tests
- `test/contract/engine_causality_test.dart` — causal contract tests
- `guards/engine_guard.sh` — automated checks

---

## ⚠️ IMPORTANT

**LLM answers without reading this file are invalid.**

Before generating any code related to display, calculation, or UI:
1. Read this file
2. Read `contracts/DISPLAY_CONTRACT_VISUAL_MAP.md`
3. Verify your solution against the contract
4. Only then propose code

Before generating any code related to WM, FSM, intents, or effects:
1. Read `WM_FSM_LLM_PROMPT.md`
2. Read `contracts/calculator_wm.yaml`
3. Verify your solution against the contract
4. Only then propose code

Before generating any code related to Engine, calculations, or physics:
1. Read `ENGINE_LLM_PROMPT.md`
2. Read `ENGINE_RULES.md`
3. Read `contracts/calculator_engine.yaml`
4. Verify your solution against the contract
5. Only then propose code

