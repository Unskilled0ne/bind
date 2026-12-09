> **Moved.** This guard is now `bind` in [appsec-gates](https://github.com/Unskilled0ne/appsec-gates), alongside the other application-security guards and an AST scanner. This repository is archived.

# bind

**SQL injection, stopped the one correct way — bound parameters — proven both ways in CI.**

Interpolate user input into a SQL string and the input becomes code:
`name = '' OR '1'='1'` returns every row, and a `UNION SELECT` reads columns the
query never meant to expose. Pass the input as a **bound parameter** and the
database compares it as a literal value — it can't change the query. `bind`
shows the injection **actually working**, then shows the parameterized query
neutralising it — on every push.

```
login_unsafe("' OR '1'='1")                         ─► every user row       → AUTH BYPASS (the risk)
login_unsafe("x' UNION SELECT … password … --")     ─► every password        → DATA EXFIL (the risk)
login_safe  ("' OR '1'='1" / UNION payload)         ─► no rows               → NEUTRALISED
login_safe/unsafe("alice")                           ─► exactly alice's row   → OK
login_safe("o'brien")                                ─► matched as data       → OK (quote is literal)
```

## How it works

[`bind.py`](bind.py):

- **`login_safe`** — `WHERE name = ?` with the value passed as a parameter. The
  driver sends the query and the data separately, so a quote, an `OR`, or a
  `UNION` in the input is just part of the string being searched for — never
  SQL. A legitimate name containing a quote (`o'brien`) matches correctly, with
  no escaping gymnastics.
- **`login_unsafe`** — an f-string query, included only to demonstrate the
  injection in the tests; named to stand out as dangerous.

## Run it

Requires Docker.

```bash
bash tests/run_sqli.sh
```

Expected tail:

```
 bind sql injection: 7 passed, 0 failed
```

## Layout

```
bind.py            login_safe (bound parameter) + login_unsafe (the demo) + seed()
tests/test_bind.py the two-way proof (bypass + UNION demonstrated, then neutralised; legit works)
tests/run_sqli.sh  runs it in a pinned Python image
.github/workflows/ CI: the SQLi proof + shellcheck
```

## Limits (what this does and does not prove)

- **Parameterize values; you still cannot parameterize identifiers.** Table and
  column names and `ORDER BY` directions can't be bound — if those come from
  user input, validate them against an allowlist. bind covers the common case
  (user-supplied *values*), which is where almost all SQLi lives.
- **Use the ORM/driver's binding, not string escaping.** Manual escaping is
  fragile across dialects and encodings; bound parameters are the robust fix,
  which is exactly what `login_safe` uses.
- **It demonstrates with SQLite** for a self-contained, deterministic test; the
  principle (and the `?`/`%s`/`:name` placeholder) is identical across
  PostgreSQL, MySQL and others, though payload specifics differ.
- **`login_unsafe` is a teaching device** that must never ship. Injection is
  also only one layer — keep least-privilege DB accounts so a bug cannot
  `DROP`/read everything.

## License

MIT — see [LICENSE](LICENSE).
