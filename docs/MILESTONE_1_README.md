# A7sably - Dynamic Calculation Engine

## Milestone 1: Foundation Complete ✅

A Flutter-based calculation and logic engine that executes computational workflows defined in JSON.

---

## 📋 What's Implemented (Milestone 1)

### Core Architecture
- ✅ **Models Layer**: Complete data models for forms, fields, computed fields, rules, and result messages
- ✅ **Engine Layer**: FormEngine (ChangeNotifier) with values map and FormLoader for JSON parsing
- ✅ **UI Layer**: Beautiful Material 3 interface with proper spacing, icons, and theme colors

### Features Working Now
- ✅ Load form definitions from JSON assets
- ✅ Parse complete JSON specification (including future sections)
- ✅ Display form metadata beautifully
- ✅ Show input field information with constraints
- ✅ Loading and error states
- ✅ Dark mode support
- ✅ Hot reload enabled

### Not Yet Implemented (Future Milestones)
- ❌ Input widgets / value capture (Milestone 2)
- ❌ Field validation (Milestone 3)
- ❌ Expression evaluation / computation (Milestone 4)
- ❌ Dependency graph (Milestone 5)
- ❌ Rules engine (Milestone 6)
- ❌ Result messages (Milestone 7)

---

## 🚀 Quick Start

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Run on specific device
flutter run -d <device-id>

# For web
flutter run -d chrome
```

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/                            # Data models (pure Dart)
│   ├── form_definition.dart          # Complete form specification
│   ├── field_definition.dart         # Input field model
│   ├── computed_field.dart           # Computed field model
│   ├── rule_definition.dart          # Rule model
│   └── result_message.dart           # Result message model
├── engine/                            # Calculation engine (the brain)
│   ├── form_loader.dart              # JSON loading & parsing
│   └── form_engine.dart              # State management & values map
└── ui/                                # Presentation layer
    ├── theme/
    │   └── app_theme.dart            # Material 3 theme config
    ├── screens/
    │   └── form_runner_screen.dart   # Main calculator interface
    └── widgets/
        └── field_list_item.dart      # Field metadata card

assets/
└── forms/
    └── average_calc.json             # Sample calculation spec
```

---

## 🎨 Design Principles

### Material 3 UI Standards
- **Cards**: Rounded corners (12px), elevation: 1
- **Spacing**: Only 8, 12, 16, 24 multiples
- **Colors**: Theme colors only, no hardcoded values
- **Icons**: Appropriate icons throughout
- **Typography**: Clear visual hierarchy
- **Responsiveness**: Works on all screen sizes

### Architecture Standards
- **Separation of Concerns**: Models, Engine, UI are completely separate
- **No Logic in UI**: All business logic lives in the engine layer
- **Immutable Models**: Where appropriate
- **Error Handling**: Comprehensive error handling at every layer
- **Null Safety**: Full null-safe Dart

---

## 📖 JSON Schema (v1)

```json
{
  "schemaVersion": 1,
  "formId": "unique_id",
  "title": "Form Title",
  "description": "Description text",
  "settings": {
    "validateOn": "submit|change|blur",
    "decimalPrecision": 2,
    "submitButtonText": "Calculate"
  },
  "fields": [
    {
      "id": "field_id",
      "label": "Field Label",
      "type": "number|text|email|phone|date|dropdown|checkbox",
      "required": true,
      "ui": {
        "hint": "Hint text",
        "keyboard": "number|text|email|phone"
      },
      "constraints": {
        "min": 0,
        "max": 1000,
        "step": 1,
        "minLength": 3,
        "maxLength": 50,
        "pattern": "regex"
      }
    }
  ],
  "computed": [
    {
      "id": "computed_id",
      "label": "Computed Label",
      "type": "number",
      "dependsOn": ["field1", "field2"],
      "expression": "(field1 + field2) / 2",
      "ui": {
        "show": true
      }
    }
  ],
  "rules": [
    {
      "id": "rule_id",
      "when": "field1 < 0",
      "severity": "error|warning|info",
      "message": "Error message"
    }
  ],
  "resultMessages": [
    {
      "id": "message_id",
      "when": "computed_id != null",
      "type": "info|success|warning|error",
      "message": "Result is {computed_id}"
    }
  ]
}
```

---

## 🔧 Development

### Run Tests
```bash
flutter test
```

### Analyze Code
```bash
flutter analyze
```

### Format Code
```bash
flutter format lib
```

### Add New Form
1. Create JSON file in `assets/forms/`
2. Follow the schema above
3. Update `FormRunnerScreen` to load your JSON
4. Run the app

---

## 💡 How It Works

### Data Flow

```
JSON Asset → FormLoader → FormDefinition → FormEngine → UI
                ↓              ↓              ↓
            Parse JSON    Validate     Values Map
```

### State Management

1. **FormEngine** (ChangeNotifier) holds the state
2. **Values Map** stores all field and computed values
3. **UI** listens to engine via ListenableBuilder
4. **Updates** trigger notifyListeners() → UI rebuilds

### Future: Computation Flow (Milestone 4+)

```
User Input → setValue() → Dependency Graph → Recompute → Rules → UI Update
```

---

## 📝 Sample Form: Average Calculator

The included `average_calc.json` demonstrates:

- **2 input fields**: First number, Second number
- **1 computed field**: Average = (a + b) / 2
- **1 validation rule**: Numbers cannot be negative
- **1 result message**: Display the calculated average

Try it by running the app!

---

## 🎯 Next Steps (Milestone 2)

1. Create input widgets (TextField, NumberField, etc.)
2. Bind widgets to FormEngine.setValue()
3. Display real-time values
4. Add submit button functionality

---

## 📚 Documentation

- See `MILESTONE_1_SUMMARY.md` for detailed implementation summary
- Check plan file for complete roadmap
- Code is heavily documented with inline comments

---

## 🤝 Contributing

This is a milestone-based project. Please ensure:
- Follow Material 3 design principles
- Keep logic in engine layer, not UI
- Write tests for new features
- Document code thoroughly

---

## ⚖️ License

See LICENSE file

---

## 🙏 Credits

Built as a dynamic calculation engine for A7sably.

**Current Status**: Milestone 1 Complete ✅  
**Next Milestone**: Input Widgets & Value Capture

Enjoy building powerful calculations with JSON! 🚀
