# File Guide - Milestone 1

## 📂 Complete File List

### Assets
| File | Purpose |
|------|---------|
| `assets/forms/average_calc.json` | Sample form specification with all sections |

### Models (Data Layer)
| File | Classes | Purpose |
|------|---------|---------|
| `lib/models/field_definition.dart` | `FieldUI`, `FieldConstraints`, `FieldDefinition` | Input field models with UI and constraint properties |
| `lib/models/computed_field.dart` | `ComputedField` | Model for calculated/derived fields |
| `lib/models/rule_definition.dart` | `RuleDefinition` | Model for validation rules |
| `lib/models/result_message.dart` | `ResultMessage` | Model for conditional result messages |
| `lib/models/form_definition.dart` | `FormSettings`, `FormDefinition` | Complete form specification model |

### Engine (Business Logic)
| File | Classes | Purpose |
|------|---------|---------|
| `lib/engine/form_loader.dart` | `FormLoader` | Static utility to load & parse JSON from assets |
| `lib/engine/form_engine.dart` | `FormEngine` | Core state manager (ChangeNotifier) with values map |

### UI (Presentation)
| File | Purpose |
|------|---------|
| `lib/ui/theme/app_theme.dart` | Material 3 theme configuration (light & dark) |
| `lib/ui/widgets/field_list_item.dart` | Card widget displaying field metadata |
| `lib/ui/screens/form_runner_screen.dart` | Main screen with loading/error/content states |
| `lib/main.dart` | App entry point |

### Tests
| File | Purpose |
|------|---------|
| `test/widget_test.dart` | Basic app load test |

### Configuration
| File | Purpose |
|------|---------|
| `pubspec.yaml` | Dependencies and assets configuration |
| `analysis_options.yaml` | Linter configuration |

---

## 🎯 Quick Reference

### Need to...

**Add a new field type?**
→ Update `_getFieldIcon()` in `field_list_item.dart`

**Change the theme colors?**
→ Edit `app_theme.dart` → `ColorScheme.fromSeed()`

**Load a different JSON file?**
→ Update `_loadForm()` in `form_runner_screen.dart`

**Add a new model property?**
→ Update the model class + `fromJson()` + `toJson()`

**Change spacing/padding?**
→ Check the UI file, use only 8/12/16/24 multiples

**Add validation logic?**
→ Will go in `form_engine.dart` in future milestones

**Add computation logic?**
→ Will go in `form_engine.dart` in future milestones

---

## 📊 Lines of Code (Approximate)

| Category | Files | Lines |
|----------|-------|-------|
| Models | 5 | ~400 |
| Engine | 2 | ~150 |
| UI | 4 | ~600 |
| Assets | 1 | ~70 |
| **Total** | **12** | **~1,220** |

---

## 🔍 Key Files to Understand

1. **Start here**: `lib/main.dart` - Entry point
2. **Then**: `lib/ui/screens/form_runner_screen.dart` - Main UI logic
3. **Then**: `lib/engine/form_engine.dart` - State management
4. **Then**: `lib/models/form_definition.dart` - Data structure
5. **Finally**: Explore other models and widgets

---

## 🎨 UI Component Hierarchy

```
MaterialApp (main.dart)
└── FormRunnerScreen (form_runner_screen.dart)
    ├── AppBar
    │   └── Title + Icon
    └── Body (SingleChildScrollView)
        ├── Header Card
        │   ├── Title + Icon
        │   ├── Description
        │   └── Settings Chips
        ├── Input Parameters Section
        │   └── FieldListItem (field_list_item.dart) × N
        │       ├── Label + Type Badge + Required Indicator
        │       ├── Hint Row
        │       └── Constraints Chips
        └── Future Sections (Computed, Rules, Messages)
            └── Placeholder Cards
```

---

## 📦 Dependencies Used

From `pubspec.yaml`:

- `flutter: sdk` - Framework
- `cupertino_icons: ^1.0.8` - iOS-style icons
- `flutter_test: sdk` (dev) - Testing framework
- `flutter_lints: ^6.0.0` (dev) - Linter rules

**No external packages used** - Pure Flutter implementation!

---

## 🔄 Data Flow

### Load Form
```
User opens app
    ↓
FormRunnerScreen.initState()
    ↓
FormEngine.loadForm('assets/forms/average_calc.json')
    ↓
FormLoader.loadForm() → Parse JSON
    ↓
FormDefinition.fromJson() → Validate & create models
    ↓
FormEngine stores definition + initializes values map
    ↓
notifyListeners() → UI rebuilds
    ↓
Display form with fields
```

### Future: User Input (Milestone 2)
```
User enters value
    ↓
Widget calls FormEngine.setValue(fieldId, value)
    ↓
Engine updates values map
    ↓
notifyListeners() → UI updates
```

### Future: Computation (Milestone 4)
```
setValue() triggered
    ↓
Check dependencies
    ↓
Recompute dependent fields
    ↓
Update computed values in map
    ↓
notifyListeners() → Show results
```

---

## 🐛 Common Issues & Solutions

**Issue**: "Unable to load asset"
- **Solution**: Check `pubspec.yaml` has `assets: - assets/forms/`
- Run `flutter pub get` after changing pubspec

**Issue**: "type 'Null' is not a subtype of..."
- **Solution**: Check JSON structure matches schema
- Ensure required fields are present

**Issue**: Hot reload not working
- **Solution**: Hot restart (Shift+R in terminal)
- Or stop and run again

**Issue**: Theme not applying
- **Solution**: Check `main.dart` uses `AppTheme.lightTheme`
- Verify MaterialApp is using `theme` parameter

**Issue**: Deprecation warnings
- **Solution**: These are info-level warnings about newer APIs
- Safe to ignore for now, will update in future

---

## ✅ Checklist for New Features

Before adding new code:

- [ ] Determine which layer it belongs to (Model/Engine/UI)
- [ ] Keep business logic out of widgets
- [ ] Use theme colors, not hardcoded colors
- [ ] Follow spacing system (8/12/16/24)
- [ ] Add error handling
- [ ] Update documentation
- [ ] Test on different screen sizes
- [ ] Verify hot reload works

---

This guide helps you navigate the codebase quickly. Happy coding! 🚀
