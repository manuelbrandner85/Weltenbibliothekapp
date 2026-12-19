// Simple syntax colouring for the code picture (Weltenbibliothek 7.0,
// items 16 and 17, instead of Carbon and Ray.so). Splits code into parts
// (keyword, text, comment, number, ...) for the common languages. It is a
// tokenizer, not a full parser: good enough for a picture.

enum CodeArt { normal, wort, text, kommentar, zahl, typ, zeichen }

class CodeTeil {
  const CodeTeil(this.text, this.art);
  final String text;
  final CodeArt art;
}

enum CodeSprache {
  automatisch,
  dart,
  javascript,
  python,
  kotlin,
  html,
  sql,
  shell
}

const kSprachNamen = {
  CodeSprache.automatisch: 'Automatisch',
  CodeSprache.dart: 'Dart',
  CodeSprache.javascript: 'JavaScript',
  CodeSprache.python: 'Python',
  CodeSprache.kotlin: 'Kotlin',
  CodeSprache.html: 'HTML',
  CodeSprache.sql: 'SQL',
  CodeSprache.shell: 'Shell',
};

const _woerter = <CodeSprache, Set<String>>{
  CodeSprache.dart: {
    'abstract',
    'as',
    'async',
    'await',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'default',
    'else',
    'enum',
    'extends',
    'false',
    'final',
    'finally',
    'for',
    'if',
    'import',
    'in',
    'is',
    'late',
    'mixin',
    'new',
    'null',
    'override',
    'required',
    'return',
    'static',
    'super',
    'switch',
    'this',
    'throw',
    'true',
    'try',
    'var',
    'void',
    'while',
    'with',
    'yield',
    'factory',
    'get',
    'set',
    'part',
    'library',
    'export',
    'sealed',
  },
  CodeSprache.javascript: {
    'async',
    'await',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'default',
    'delete',
    'do',
    'else',
    'export',
    'extends',
    'false',
    'finally',
    'for',
    'from',
    'function',
    'if',
    'import',
    'in',
    'instanceof',
    'let',
    'new',
    'null',
    'of',
    'return',
    'super',
    'switch',
    'this',
    'throw',
    'true',
    'try',
    'typeof',
    'undefined',
    'var',
    'void',
    'while',
    'yield',
    'interface',
    'type',
    'enum',
    'implements',
    'private',
    'public',
  },
  CodeSprache.python: {
    'and',
    'as',
    'assert',
    'async',
    'await',
    'break',
    'class',
    'continue',
    'def',
    'del',
    'elif',
    'else',
    'except',
    'False',
    'finally',
    'for',
    'from',
    'global',
    'if',
    'import',
    'in',
    'is',
    'lambda',
    'None',
    'nonlocal',
    'not',
    'or',
    'pass',
    'raise',
    'return',
    'True',
    'try',
    'while',
    'with',
    'yield',
    'self',
    'print',
  },
  CodeSprache.kotlin: {
    'as',
    'break',
    'class',
    'continue',
    'do',
    'else',
    'false',
    'for',
    'fun',
    'if',
    'in',
    'interface',
    'is',
    'null',
    'object',
    'package',
    'return',
    'super',
    'this',
    'throw',
    'true',
    'try',
    'typealias',
    'val',
    'var',
    'when',
    'while',
    'import',
    'private',
    'override',
    'data',
    'suspend',
    'companion',
    'lateinit',
    'open',
  },
  CodeSprache.sql: {
    'select',
    'from',
    'where',
    'and',
    'or',
    'not',
    'insert',
    'into',
    'values',
    'update',
    'set',
    'delete',
    'create',
    'table',
    'drop',
    'alter',
    'join',
    'left',
    'right',
    'inner',
    'outer',
    'on',
    'group',
    'by',
    'order',
    'having',
    'limit',
    'as',
    'distinct',
    'null',
    'is',
    'in',
    'like',
    'union',
    'primary',
    'key',
    'references',
    'default',
    'index',
    'policy',
    'using',
  },
  CodeSprache.shell: {
    'if',
    'then',
    'else',
    'elif',
    'fi',
    'for',
    'in',
    'do',
    'done',
    'while',
    'case',
    'esac',
    'function',
    'return',
    'export',
    'local',
    'echo',
    'cd',
    'sudo',
    'git',
    'npm',
    'flutter',
  },
  CodeSprache.html: {},
};

/// Guesses the language from typical words.
CodeSprache spracheErkennen(String code) {
  final c = code;
  int treffer(List<String> zeichen) =>
      zeichen.where((z) => c.contains(z)).length;
  final punkte = <CodeSprache, int>{
    CodeSprache.html: treffer(['</', '<div', '<!DOCTYPE', '<html', 'class="']),
    CodeSprache.python:
        treffer(['def ', 'elif ', 'import ', 'self', ':\n', 'None', 'print(']),
    CodeSprache.dart: treffer([
      'final ',
      'Widget',
      'void main',
      '@override',
      'late ',
      "import 'package:"
    ]),
    CodeSprache.kotlin:
        treffer(['fun ', 'val ', 'when (', 'data class', 'suspend ']),
    CodeSprache.javascript:
        treffer(['function', 'const ', '=>', 'let ', 'console.', 'require(']),
    CodeSprache.sql: treffer(
        ['SELECT ', 'select ', ' FROM ', ' from ', 'WHERE ', 'INSERT ']),
    CodeSprache.shell: treffer(['#!/', r'$ ', 'echo ', '&& ', 'sudo ', 'fi\n']),
  };
  var beste = CodeSprache.javascript;
  var max = 0;
  punkte.forEach((s, p) {
    if (p > max) {
      max = p;
      beste = s;
    }
  });
  return beste;
}

bool _isWortzeichen(int c) =>
    (c >= 48 && c <= 57) ||
    (c >= 65 && c <= 90) ||
    (c >= 97 && c <= 122) ||
    c == 95 ||
    c == 36;

/// Splits [code] into coloured parts. Joining all texts gives [code] back.
List<CodeTeil> codeZerlegen(String code, CodeSprache sprache) {
  final s =
      sprache == CodeSprache.automatisch ? spracheErkennen(code) : sprache;
  if (s == CodeSprache.html) return _html(code);
  final woerter = _woerter[s] ?? const <String>{};
  final hash = s == CodeSprache.python || s == CodeSprache.shell;
  final sql = s == CodeSprache.sql;
  final out = <CodeTeil>[];
  var i = 0;
  final n = code.length;
  void add(int von, CodeArt art) =>
      out.add(CodeTeil(code.substring(von, i), art));

  while (i < n) {
    final start = i;
    final c = code[i];
    // Comments
    if ((c == '/' && i + 1 < n && code[i + 1] == '/' && !hash && !sql) ||
        (c == '#' && hash) ||
        (c == '-' && sql && i + 1 < n && code[i + 1] == '-')) {
      while (i < n && code[i] != '\n') {
        i++;
      }
      add(start, CodeArt.kommentar);
      continue;
    }
    if (c == '/' && i + 1 < n && code[i + 1] == '*' && !hash) {
      final ende = code.indexOf('*/', i + 2);
      i = ende < 0 ? n : ende + 2;
      add(start, CodeArt.kommentar);
      continue;
    }
    // Strings, also triple-quoted
    if (c == '"' || c == "'" || c == '`') {
      final drei = i + 2 < n && code[i + 1] == c && code[i + 2] == c;
      if (drei) {
        final ende = code.indexOf('$c$c$c', i + 3);
        i = ende < 0 ? n : ende + 3;
      } else {
        i++;
        while (i < n && code[i] != c && code[i] != '\n') {
          if (code[i] == '\\') i++;
          i++;
        }
        if (i < n && code[i] == c) i++;
        if (i > n) i = n;
      }
      add(start, CodeArt.text);
      continue;
    }
    // Numbers
    if (RegExp(r'[0-9]').hasMatch(c)) {
      while (i < n && RegExp(r'[0-9a-fA-FxX._]').hasMatch(code[i])) {
        i++;
      }
      add(start, CodeArt.zahl);
      continue;
    }
    // Words
    if (_isWortzeichen(c.codeUnitAt(0)) || c == '@') {
      i++;
      while (i < n && _isWortzeichen(code.codeUnitAt(i))) {
        i++;
      }
      final wort = code.substring(start, i);
      final klein = sql ? wort.toLowerCase() : wort;
      final art = woerter.contains(klein)
          ? CodeArt.wort
          : wort.startsWith('@')
              ? CodeArt.wort
              : RegExp(r'^[A-Z][A-Za-z0-9_]*$').hasMatch(wort) && !sql
                  ? CodeArt.typ
                  : CodeArt.normal;
      out.add(CodeTeil(wort, art));
      continue;
    }
    if ('{}[]()<>=+-*/%!&|^~?:;.,'.contains(c)) {
      i++;
      add(start, CodeArt.zeichen);
      continue;
    }
    i++;
    add(start, CodeArt.normal);
  }
  return _zusammenfassen(out);
}

List<CodeTeil> _html(String code) {
  final out = <CodeTeil>[];
  final re = RegExp(r'<!--[\s\S]*?-->|<\/?[A-Za-z][^>]*>|[^<]+|<');
  for (final m in re.allMatches(code)) {
    final t = m[0]!;
    if (t.startsWith('<!--')) {
      out.add(CodeTeil(t, CodeArt.kommentar));
    } else if (t.startsWith('<') && t.length > 1) {
      // Tag name as keyword, attribute values as text.
      final teile = RegExp(r'"[^"]*"|' "'[^']*'" r'|[^"\x27]+').allMatches(t);
      for (final p in teile) {
        final x = p[0]!;
        out.add(CodeTeil(
            x,
            x.startsWith('"') || x.startsWith("'")
                ? CodeArt.text
                : CodeArt.wort));
      }
    } else {
      out.add(CodeTeil(t, CodeArt.normal));
    }
  }
  return _zusammenfassen(out);
}

/// Joins neighbouring parts of the same kind, fewer spans to draw.
List<CodeTeil> _zusammenfassen(List<CodeTeil> teile) {
  final out = <CodeTeil>[];
  for (final t in teile) {
    if (out.isNotEmpty && out.last.art == t.art) {
      out[out.length - 1] = CodeTeil(out.last.text + t.text, t.art);
    } else {
      out.add(t);
    }
  }
  return out;
}
