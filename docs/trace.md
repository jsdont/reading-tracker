# A year with the wrong wire type

Reproduce: `flutter test tool/trace_probe.dart -r expanded`. The input is *The Hobbit*, `/works/OL27482W`, with `"first_publish_year":"1937"` instead of a number. The probe passes raw JSON through the same model without the production repository's error mapping.

```text
FormatException: first_publish_year: expected num?, received String
#0      field (package:reading_tracker/core/api/json_field.dart:5:3)
#1      new Book.fromJson (package:reading_tracker/features/catalogue/book.dart:35:13)
#2      BrokenWire.search (tool/trace_probe.dart:16:32)
<asynchronous suspension>
#3      CatalogueModel.load (package:reading_tracker/features/catalogue/catalogue_model.dart:24:20)
<asynchronous suspension>
#4      main.<anonymous closure> (tool/trace_probe.dart:22:5)
<asynchronous suspension>
#5      Declarer.test.<anonymous closure>.<anonymous closure> (package:test_api/src/backend/declarer.dart:253:15)
<asynchronous suspension>
#6      Declarer.test.<anonymous closure> (package:test_api/src/backend/declarer.dart:250:11)
<asynchronous suspension>
#7      Invoker._waitForOutstandingCallbacks.<anonymous closure> (package:test_api/src/backend/invoker.dart:318:9)
<asynchronous suspension>
```

**Message:** the problem is the wire type of a specific field, not connectivity.
**First own frame:** column 3 of `json_field.dart:5` rejects the value, called from the book decoder at column 13.
**Path:** `CatalogueModel.load` awaited the repository; `BrokenWire.search` resumed and invoked the decoder. The HTTP repository catches the same `FormatException` and reports `BadResponseException('books: …')`; `book_repository_cases.dart` checks both the resource and the field through `MockClient`.
