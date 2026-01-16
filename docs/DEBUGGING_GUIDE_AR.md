# 🔍 دليل تتبع الأخطاء (Debugging Guide)

## المشكلة الأصلية
كانت الـ tests بتفشل مع رسالة خطأ غريبة:
```
ExpressionError at position 1: Unexpected character: 0
```

المشكلة كانت في أي expression فيه رقم `0` (مثل `10`, `20`, `30`)

---

## 🎯 المنهجية: من العام للخاص (Top-Down Debugging)

### المبدأ الأساسي
ابدأ من الخطأ العام → ضيّق نطاق البحث → وصّل للسبب الجذري

---

## 📋 الخطوات التفصيلية

### 1️⃣ تشغيل الـ Tests وفهم الخطأ

```bash
flutter test test/engine/ternary_expression_test.dart
```

**الهدف**: شوف أي test بيفشل بالضبط

**النتيجة**: 
- 13 من 14 test فشلوا
- كلهم عندهم نفس الخطأ: `Unexpected character: 0`
- الخطأ جاي من الـ tokenizer

**الاستنتاج**: المشكلة في الـ tokenizer، مش في الـ parser أو evaluator

---

### 2️⃣ عزل المشكلة - اختبار بسيط جداً

```bash
# أنشأت test بسيط جداً
flutter test test/engine/tokenizer_debug_test.dart
```

**الكود**:
```dart
test('tokenize simple number 10', () {
  final tokenizer = Tokenizer('10');
  final tokens = tokenizer.tokenize();
  expect(tokens[0].lexeme, '10');
});
```

**الهدف**: اختبر أبسط حالة ممكنة (رقم `10` لوحده)

**النتيجة**: فشل! يبقى المشكلة أساسية جداً في الـ tokenizer

---

### 3️⃣ إضافة Debug Output - فهم التدفق

أضفت `print` statements في الكود لأشوف إيه اللي بيحصل:

```dart
void _scanToken() {
  final start = _current;
  final char = _advance();
  print('_scanToken: start=$start, char="$char", _current=$_current');
  // ...
}

void _number(int start) {
  print('_number: start=$start, _current=$_current, peek="${_peek()}"');
  // ...
}

String _peek() {
  print('  _peek: _current=$_current, source.length=${source.length}');
  // ...
}

bool _isDigit(String char) {
  print('  _isDigit: char="$char", code=${char.codeUnitAt(0)}');
  // ...
}
```

**الهدف**: أتتبع execution flow بالتفصيل

---

### 4️⃣ تشغيل الـ Test مع الـ Debug Output

```bash
flutter test test/engine/tokenizer_debug_test.dart --plain-name "tokenize simple number 10"
```

**الأمر `--plain-name`**: يشغل test واحد بس (مش كل الـ tests)

**النتيجة**:
```
_scanToken: start=0, char="1", _current=1
  _isDigit: char="1", code=49, zero=48, nine=57, result=true
  _peek: _current=1, source.length=2, atEnd=false
    returning "0" (code=48)
  _isDigit: char is null terminator
_number: start=0, _current=1, peek="0", isDigit=false
```

**الملاحظة المهمة**: 
- `_peek()` بيرجع `"0"` (code=48) ✅
- لكن `_isDigit()` بيشوف "null terminator" ❌

**الاستنتاج**: في مشكلة في المقارنة `char == '\0'`

---

### 5️⃣ فهم المشكلة - Character Comparison

**السبب**:
```dart
bool _isDigit(String char) {
  if (char == '\0') return false;  // ❌ المشكلة هنا!
  // ...
}
```

في Dart:
- `'0'` = الرقم صفر (code = 48)
- `'\0'` = null terminator (code = 0)

لكن المقارنة `'0' == '\0'` كانت بترجع `true` بالغلط!

---

### 6️⃣ الحل - استخدام Code Units

```dart
bool _isDigit(String char) {
  // بدل المقارنة بالـ string، قارن الـ code
  if (char.isEmpty || char.codeUnitAt(0) == 0) return false;
  
  final code = char.codeUnitAt(0);
  return code >= '0'.codeUnitAt(0) && code <= '9'.codeUnitAt(0);
}
```

**الشرح**:
- `char.codeUnitAt(0)`: يرجع الـ ASCII code للحرف
- `'0'.codeUnitAt(0)`: يرجع 48
- `'\0'.codeUnitAt(0)`: يرجع 0
- دلوقتي المقارنة دقيقة ✅

---

### 7️⃣ مشكلة إضافية - RangeError

بعد الحل الأول، ظهر خطأ جديد:
```
RangeError (index): Invalid value: Not in inclusive range 0..1: 2
```

**السبب**: الـ while loop كان بيحاول يقرأ بعد نهاية الـ string

**الحل**: أضفت `!_isAtEnd()` guard:
```dart
void _number(int start) {
  while (!_isAtEnd() && _isDigit(_peek())) {
    _advance();
  }
  // ...
}
```

---

### 8️⃣ التحقق النهائي

```bash
# اختبار الـ tokenizer
flutter test test/engine/tokenizer_debug_test.dart
# ✅ All tests passed!

# اختبار الـ ternary expressions
flutter test test/engine/ternary_expression_test.dart
# ✅ All 14 tests passed!

# اختبار transport fare
flutter test test/engine/transport_fare_test.dart
# ✅ All 5 tests passed!

# كل الـ tests
flutter test
# ✅ 226 out of 232 tests passed!
```

---

## 🛠️ الأوامر المستخدمة وشرحها

### 1. `flutter test [path]`
**الوظيفة**: يشغل الـ unit tests
```bash
# كل الـ tests
flutter test

# ملف واحد بس
flutter test test/engine/tokenizer_debug_test.dart

# test واحد بس
flutter test test/engine/tokenizer_debug_test.dart --plain-name "tokenize simple number 10"
```

---

### 2. `grep` - البحث في النتائج
**الوظيفة**: يفلتر output ويعرض السطور اللي فيها كلمة معينة

```bash
# ابحث عن كلمة "Error"
flutter test 2>&1 | grep "Error"

# ابحث مع عرض 3 سطور بعد كل نتيجة
flutter test 2>&1 | grep -A 3 "Error"

# ابحث عن أكتر من كلمة
flutter test 2>&1 | grep -E "(Error|warning)"
```

**شرح `2>&1`**: يحول الـ errors لـ standard output عشان `grep` يقدر يقراها

---

### 3. `tail` - عرض آخر سطور
**الوظيفة**: يعرض آخر N سطر من الـ output

```bash
# آخر 3 سطور
flutter test 2>&1 | tail -3

# آخر 10 سطور
flutter test 2>&1 | tail -10
```

---

### 4. `head` - عرض أول سطور
**الوظيفة**: يعرض أول N سطر من الـ output

```bash
# أول 20 سطر
flutter test 2>&1 | head -20
```

---

### 5. Combining Commands (الأوامر المركبة)

```bash
# ابحث عن "Error" واعرض أول 10 نتيجة
flutter test 2>&1 | grep "Error" | head -10

# ابحث عن "_isDigit" واعرض آخر 5 نتائج
flutter test 2>&1 | grep "_isDigit" | tail -5

# عد عدد الـ errors
flutter test 2>&1 | grep "Error" | wc -l
```

---

## 📊 استراتيجية الـ Debugging

### 1. **Reproduce** (أعد إنتاج المشكلة)
```bash
flutter test test/engine/ternary_expression_test.dart
```
✅ تأكد إن المشكلة موجودة فعلاً

---

### 2. **Isolate** (اعزل المشكلة)
```bash
# اختبر أبسط حالة ممكنة
flutter test test/engine/tokenizer_debug_test.dart
```
✅ ضيّق نطاق البحث

---

### 3. **Instrument** (أضف أدوات قياس)
```dart
print('Debug: variable=$value');
```
✅ افهم إيه اللي بيحصل جوا الكود

---

### 4. **Analyze** (حلل البيانات)
```bash
flutter test 2>&1 | grep "_isDigit"
```
✅ ركز على الجزء المهم من الـ output

---

### 5. **Hypothesize** (افترض السبب)
"المشكلة في المقارنة `char == '\0'`"

---

### 6. **Test** (اختبر الفرضية)
```dart
// غيّر الكود
if (char.codeUnitAt(0) == 0) return false;
```
✅ شوف لو الحل نجح

---

### 7. **Verify** (تحقق من الحل)
```bash
flutter test
```
✅ تأكد إن كل حاجة شغالة

---

## 🎓 نصائح مهمة

### 1. ابدأ بسيط
```dart
// ❌ لا تختبر حالة معقدة أول حاجة
'(a + b) / 2 * (c - d)'

// ✅ ابدأ بأبسط حالة
'10'
```

---

### 2. استخدم Print Debugging
```dart
print('🔍 Debug: x=$x, y=$y');
print('📍 Checkpoint 1 reached');
print('⚠️ Warning: value is null');
```

استخدم emojis عشان تلاقي الـ output بسرعة!

---

### 3. اختبر فرضية واحدة في المرة
```dart
// ❌ لا تغير أكتر من حاجة مرة واحدة
// ✅ غير حاجة واحدة واختبر
```

---

### 4. احتفظ بنسخة من الكود الأصلي
```bash
git add -A
git commit -m "before debugging"
```

لو حصل حاجة غلط، ترجع بسهولة:
```bash
git reset --hard HEAD
```

---

### 5. اكتب Test للـ Bug
```dart
test('tokenize number 10', () {
  // هذا الـ test كان بيفشل
  // دلوقتي بينجح
  final result = Tokenizer('10').tokenize();
  expect(result[0].lexeme, '10');
});
```

**الفائدة**: تتأكد إن الـ bug مش هيرجع تاني

---

## 🔧 أدوات إضافية

### Flutter DevTools
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

**الفوائد**:
- Inspector للـ UI
- Memory profiler
- Performance timeline
- Network inspector

---

### VS Code Debugger
1. حط breakpoint (نقطة حمرا) جنب رقم السطر
2. اضغط F5
3. الكود هيقف عند الـ breakpoint
4. تقدر تشوف قيم الـ variables

---

### Flutter Analyze
```bash
flutter analyze
```

**الفائدة**: يلاقي مشاكل محتملة في الكود قبل ما تشغله

---

## 📝 Template للـ Debugging

عند مواجهة أي مشكلة، اتبع هذا الـ template:

```markdown
## المشكلة
[وصف المشكلة]

## الخطوات لإعادة إنتاج المشكلة
1. [خطوة 1]
2. [خطوة 2]
3. [خطوة 3]

## النتيجة المتوقعة
[إيه اللي المفروض يحصل]

## النتيجة الفعلية
[إيه اللي حصل فعلاً]

## الفرضيات
1. [فرضية 1]
2. [فرضية 2]

## التجارب
- [ ] تجربة 1: [النتيجة]
- [ ] تجربة 2: [النتيجة]

## الحل
[الكود اللي حل المشكلة]

## التحقق
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing done
```

---

## 🎯 ملخص الدرس

### المشكلة
```dart
if (char == '\0') return false;  // ❌ بيقارن '0' و '\0' غلط
```

### الحل
```dart
if (char.isEmpty || char.codeUnitAt(0) == 0) return false;  // ✅
```

### الدرس المستفاد
1. **ابدأ بسيط**: اختبر أبسط حالة
2. **استخدم Print**: افهم الـ flow
3. **ضيّق النطاق**: من العام للخاص
4. **اختبر الفرضية**: غير حاجة واحدة في المرة
5. **تحقق من الحل**: اجري كل الـ tests

---

## 🚀 تطبيق على مشاريع أخرى

### مثال: مشكلة في API Call

```dart
// 1. Reproduce
test('fetch user data', () async {
  final result = await api.getUser(123);
  expect(result.name, 'Ahmed');
});

// 2. Isolate
print('🔍 API URL: ${api.baseUrl}');
print('🔍 User ID: $userId');

// 3. Instrument
final response = await http.get(url);
print('📡 Response: ${response.body}');
print('📡 Status: ${response.statusCode}');

// 4. Analyze
// هل الـ URL صح؟
// هل الـ headers موجودة؟
// هل الـ response format صح؟

// 5. Fix & Verify
```

---

## 📚 مصادر إضافية

- [Flutter Debugging Guide](https://docs.flutter.dev/testing/debugging)
- [Dart DevTools](https://dart.dev/tools/dart-devtools)
- [VS Code Flutter Extension](https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter)

---

## ✅ Checklist للـ Debugging

قبل ما تبدأ:
- [ ] فهمت رسالة الخطأ
- [ ] عندي test case يعيد إنتاج المشكلة
- [ ] عملت commit للكود الحالي

أثناء الـ Debugging:
- [ ] بدأت بأبسط حالة
- [ ] أضفت print statements
- [ ] اختبرت فرضية واحدة في المرة
- [ ] وثقت النتائج

بعد الحل:
- [ ] كل الـ tests بتنجح
- [ ] شلت الـ debug code
- [ ] عملت commit للحل
- [ ] كتبت test للـ bug

---

## 🎉 الخلاصة

الـ Debugging مش سحر، هو منهجية:

1. **افهم المشكلة** - إيه اللي حصل؟
2. **اعزل المشكلة** - فين بالضبط؟
3. **افهم السبب** - ليه حصل؟
4. **اصلح المشكلة** - إزاي نحلها؟
5. **تحقق من الحل** - الحل شغال؟

**تذكر**: كل bug فرصة للتعلم! 🚀

---

**تم بحمد الله** ✨

*إذا كان عندك أي سؤال، افتح issue في الـ repository*
