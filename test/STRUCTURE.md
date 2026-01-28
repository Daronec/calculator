# Структура папки test

## 📊 Статистика

- **Всего файлов**: 103
- **Всего директорий**: 37
- **Тестовых файлов (.dart)**: 61
- **Golden-файлов (.png)**: 29
- **Документации (.md)**: 13

---

## 📁 Полная структура

```
test/
├── 📄 README.md                          # Основная документация тестов
├── 📄 MANUAL_TESTING_GUIDE.md            # Руководство по ручному тестированию
│
├── 🧪 Тесты корневой папки (11 файлов)
│   ├── calculator_functions_test.dart
│   ├── calculator_math_test.dart
│   ├── calculator_state_test.dart
│   ├── calculator_wm_test.dart
│   ├── composite_units_parsing_test.dart
│   ├── hydraulics_service_test.dart
│   ├── memory_registers_test.dart
│   ├── paperless_tape_service_test.dart
│   ├── pipe_bend_service_test.dart
│   ├── unit_conversion_mode_test.dart
│   └── widget_test.dart
│
├── 📋 contract/ (5 файлов)
│   ├── audit_trail_test.dart
│   ├── engine_causality_test.dart
│   ├── engine_contract_skeleton_test.dart
│   ├── engine_contract_test.dart
│   └── wm_contract_test.dart
│
├── 🏗️ core/ (8 файлов)
│   ├── 📄 COVERAGE_TARGETS.md
│   ├── 📄 README.md
│   ├── 📄 SUMMARY.md
│   ├── 📄 TESTING_CHECKLIST.md
│   ├── 📄 TESTING_RULES.md
│   │
│   ├── calculators/hvac/
│   │   └── air_flow_calculator_test.dart
│   │
│   ├── hvac/
│   │   ├── duct_network_test.dart
│   │   ├── system_curve_test.dart
│   │   ├── working_point_solver_test.dart
│   │   └── equipment/
│   │       └── fan_selector_test.dart
│   │
│   ├── project/
│   │   └── calculation_snapshot_test.dart
│   │
│   └── units/
│       └── unit_value_test.dart
│
├── 🔧 domain/ (10 файлов)
│   ├── 📄 README_TESTING_RULES.md
│   ├── calculator_engine_test.dart
│   ├── engine_guard_no_nan_test.dart
│   ├── unit_conversion_roundtrip_guard_test.dart
│   ├── unit_conversion_service_test.dart
│   │
│   ├── fittings/
│   │   └── fittings_catalog_test.dart
│   │
│   ├── hydraulics/
│   │   ├── flow_regime_resolver_test.dart
│   │   ├── friction_factor_test.dart
│   │   └── local_losses_calculator_test.dart
│   │
│   └── pipes/
│       ├── pipe_catalog_test.dart
│       └── pipe_catalog_v1_3_test.dart
│
├── 📤 export/ (1 файл)
│   └── pdf/
│       └── hvac_pdf_exporter_test.dart
│
├── 🎭 fakes/ (5 файлов)
│   ├── fake_calculator_display_service.dart
│   ├── fake_memory_service.dart
│   ├── fake_note_export_service.dart
│   ├── fake_notebook_repository.dart
│   └── fake_snack_queue_controller.dart
│
├── 🎯 features/ (5 файлов)
│   ├── calculator/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── calc_button_config_test.dart
│   │   │   ├── expression_fsm/
│   │   │   │   └── expression_fsm_test.dart
│   │   │   └── routing/
│   │   │       └── calc_button_router_test.dart
│   │   ├── engine/
│   │   │   ├── expression_input_controller_test.dart
│   │   │   └── input_mode_router_test.dart
│   │   └── presentation/services/
│   │       └── 📄 README_DISPLAY_SERVICE_TESTS.md
│   │
│   └── calculations/
│       └── (golden тесты в golden/)
│
├── 🖼️ golden/ (29 PNG + 3 файла)
│   ├── 📄 README.md
│   │
│   ├── display/
│   │   ├── 📄 README.md
│   │   ├── calculator_display_golden_test.dart
│   │   ├── golden_display_helper.dart
│   │   │
│   │   ├── 📸 Golden-файлы (8 PNG)
│   │   │   ├── arithmetic_10.png
│   │   │   ├── arithmetic_10_5.png
│   │   │   ├── arithmetic_160.png
│   │   │   ├── error.png
│   │   │   ├── fraction_1_8.png
│   │   │   ├── fraction_3_16.png
│   │   │   └── pipe_15_625_in.png
│   │   │
│   │   ├── angle/ (5 PNG)
│   │   │   ├── deg.png
│   │   │   ├── deg_45.png
│   │   │   ├── deg_90.png
│   │   │   ├── in_per_ft.png
│   │   │   └── percent.png
│   │   │
│   │   ├── measurement/ (пустая папка)
│   │   │
│   │   ├── physical/ (9 PNG)
│   │   │   ├── flow_cfm.png
│   │   │   ├── flow_cfs.png
│   │   │   ├── flow_gpm.png
│   │   │   ├── pressure_bar.png
│   │   │   ├── pressure_psf.png
│   │   │   ├── pressure_psi.png
│   │   │   ├── velocity_fpm.png
│   │   │   ├── velocity_fps.png
│   │   │   └── velocity_mps.png
│   │   │
│   │   └── pipe/ (8 PNG)
│   │       ├── carc.png
│   │       ├── cut.png
│   │       ├── fit_angle.png
│   │       ├── iarc.png
│   │       ├── no_data.png
│   │       ├── oarc.png
│   │       ├── to.png
│   │       └── trav.png
│   │
│   └── widgets/
│       └── test_display_widget.dart
│
├── 🔗 integration/ (6 файлов)
│   ├── basic_arithmetic_test.dart
│   ├── calculator_test_harness.dart
│   ├── hydraulics_fittings_catalog_test.dart
│   ├── hydraulics_pipe_catalog_test.dart
│   ├── trigonometry_test.dart
│   └── wm_error_does_not_change_state_test.dart
│
├── 🔍 spies/ (2 файла)
│   ├── display_spy.dart
│   └── engine_spy.dart
│
├── 📊 tracing/ (1 файл)
│   └── result_trace.dart
│
└── 🛡️ ux_guards/ (5 файлов)
    ├── 📄 README.md
    ├── context_guard_test.dart
    ├── derived_guard_test.dart
    ├── initial_state_guard_test.dart
    ├── main_display_guard_test.dart
    └── ux_guard_helpers.dart
```

---

## 📈 Распределение по типам

### Тестовые файлы (.dart) — 61 файл

**По категориям:**
- **Unit тесты**: ~35
- **Integration тесты**: 6
- **Golden тесты**: 1
- **Contract тесты**: 5
- **UX Guard тесты**: 4

**По папкам:**
- Корень `test/`: 11
- `contract/`: 5
- `core/`: 7
- `domain/`: 10
- `export/`: 1
- `features/`: 5
- `integration/`: 6 (включая harness)
- `ux_guards/`: 5 (включая helpers)
- `golden/`: 2 (тест + helper)
- Вспомогательные (`fakes/`, `spies/`, `tracing/`): 8

### Golden-файлы (.png) — 29 файлов

- `golden/display/`: 8 (основные)
- `golden/display/angle/`: 5
- `golden/display/physical/`: 9
- `golden/display/pipe/`: 8

### Документация (.md) — 13 файлов

- `test/README.md`
- `test/MANUAL_TESTING_GUIDE.md`
- `test/core/COVERAGE_TARGETS.md`
- `test/core/README.md`
- `test/core/SUMMARY.md`
- `test/core/TESTING_CHECKLIST.md`
- `test/core/TESTING_RULES.md`
- `test/domain/README_TESTING_RULES.md`
- `test/features/calculator/presentation/services/README_DISPLAY_SERVICE_TESTS.md`
- `test/golden/README.md`
- `test/golden/display/README.md`
- `test/ux_guards/README.md`
- `test/STRUCTURE.md`

### Вспомогательные файлы (.dart, не тесты) — 10 файлов

- **Fakes**: 5 файлов (`fakes/`)
- **Spies**: 2 файла (`spies/`)
- **Helpers**: 2 файла (`golden/display/golden_display_helper.dart`, `ux_guards/ux_guard_helpers.dart`)
- **Test Harness**: 1 файл (`integration/calculator_test_harness.dart`)
- **Widgets**: 1 файл (`golden/widgets/test_display_widget.dart`)
- **Tracing**: 1 файл (`tracing/result_trace.dart`)

---

---

## 📝 Примечания

- Все тесты используют `flutter_test`
- Golden-тесты требуют `--update-goldens` для первого запуска
- Документация актуализирована и не содержит ссылок на удаленные файлы
- Структура соответствует принципу "один уровень ответственности — один файл тестов"
