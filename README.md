<p align="center">
  <img src="https://raw.githubusercontent.com/uranest/core/main/assets/logo.png" width="110" alt="Ura">
</p>

<h1 align="center">mongo</h1>

<p align="center">
  libmongoc for <a href="https://github.com/uranest/ura">ura</a>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.0.1-2F74E8" alt="version 0.0.1">
  <img src="https://img.shields.io/badge/links-mongoc--1.0-555" alt="links mongoc-1.0">
</p>

---

libmongoc and libbson bindings for Ura. Documents go in and out as JSON.

```ura
use "@/core"
use "@/json"
use "@/mongo"

fn main() i32:
    db Mongo::Db = match Mongo::open("mongodb://127.0.0.1:27017", "app"):
                   case fail(why):
                       io::fatal(why)
                       return 1
                   case ok(got): got

    note Json = Json::object()
    note.put("text", Json::text("hello"))
    match db.insert("notes", note.encode()):
        case fail(why):
            io::err(why.chars())
            return 1
        case pending():
            return 1
        case ok(id):
            io::out($"{id}\n")

    match db.find("notes", "{}"):
        case fail(why):
            io::err(why.chars())
            return 1
        case pending():
            return 1
        case ok(rows):
            io::out(rows.encode().chars())
            io::out("\n")

    match db.close():
        case fail(why):
            io::err(why.chars())
            return 1
        case pending():
            return 1
    return 0
```

A dropped `Mongo::Db` closes itself. `close()` is still there when you want the status. Calls on one `Mongo::Db` wait on a `Mutex`, so several HTTP workers can share it.

## API

| Call | Result |
|---|---|
| `Mongo::User::new(name, role, password)` | account for `addUser` |
| `Mongo::open(uri, name)` | `Promise<Mongo::Db>` |
| `db.addUser(user)` | `Status`; creates the user with `user.role` when it is set |
| `db.find(coll, filterJson)` / `db.find(coll, filter)` | `Promise<Json>` list, sorted by `id` |
| `db.insert(coll, docJson)` / `db.insert(coll, doc)` | `Promise<i32>` assigned `id` |
| `db.put(coll, doc)` | insert that document and return `Status` |
| `db.drop(coll, filterJson)` / `db.drop(coll, filter)` | `Status` |
| `db.index(coll, field, unique)` | `Status` |
| `db.count(coll)` | row count, or `-1` if the list failed |
| `db.ready()` | `bool` |
| `db.close()` | `Status` |

## Files

```
_.ura
missing.ura
bindings/_.ura
bindings/bson.ura
bindings/mongoc.ura
conn/_.ura
conn/open.ura
conn/run.ura
conn/user.ura
open.ura
user/_.ura
tests/_.ura
```

If the library is missing, `Mongo::open` fails with a clear reason.

## Install

```
ura install mongo
```

Needs `libmongoc-1.0` and `libbson-1.0`.

```
make          # install libmongoc and libbson if they are missing, any OS and arch
make server   # install mongod if missing, then listen on 27017
make check
```

`ura install` installs the Ura package. The C library is installed by `make` in that package folder. If the C library is missing, the package prints the full folder path and the command to copy: `make -C` followed by that path.

`make` writes the shared libraries into `./native`. Point `URA_LIBC` at that folder when they are not on the system path.

## Used by

This library stays in [uranest](https://github.com/uranest).
