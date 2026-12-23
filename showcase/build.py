"""Assemble the showcase page from `flutter build web` output.

Usage: python3 showcase/build.py OUT_DIR
(run `flutter build web --release --no-web-resources-cdn` in example_app first)
"""
import json, pathlib, re, shutil, sys

root = pathlib.Path(__file__).resolve().parent.parent
app, web = root / "example_app", root / "example_app/build/web"
out = pathlib.Path(sys.argv[1])

SOURCES = [
    ("lib/main.dart", "Application.onCreate plus the Hilt entry point."),
    ("lib/app.dart", "The single Activity: theme, navigation host and a lifecycle observer."),
    ("lib/core/providers.dart", "Hilt modules and app-wide ViewModels."),
    ("lib/core/router.dart", "Navigation Component graph with a bottom bar and one back stack per tab."),
    ("lib/core/network/api_client.dart", "Retrofit and OkHttp: timeouts, logging and error mapping."),
    ("lib/core/network/api_exception.dart", "A sealed class of errors."),
    ("lib/core/network/fake_server.dart", "Plays the part of MockWebServer."),
    ("lib/features/tasks/data/task.dart", "A data class with JSON mapping."),
    ("lib/features/tasks/data/task_repository.dart", "The same repository pattern you use on Android."),
    ("lib/features/tasks/presentation/task_providers.dart", "ViewModel and StateFlow, including combine()."),
    ("lib/features/tasks/presentation/task_list_screen.dart", "RecyclerView, swipe to delete and SwipeRefreshLayout."),
    ("lib/features/tasks/presentation/add_task_sheet.dart", "A BottomSheetDialogFragment with form validation."),
    ("lib/features/tasks/presentation/task_detail_screen.dart", "A detail Fragment that receives an id argument."),
    ("lib/features/tasks/presentation/task_actions.dart", "Shows a Snackbar when a write fails."),
    ("lib/features/state_lab/state_lab_screen.dart", "Four state management styles side by side."),
    ("lib/features/settings/settings_screen.dart", "Preferences and the lifecycle log."),
    ("test/task_repository_test.dart", "A JUnit test of the repository."),
    ("test/app_test.dart", "Espresso-style UI tests that run without a device."),
    ("pubspec.yaml", "build.gradle dependencies and resources."),
]
FILES = [
    "main.dart.js",
    "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm",
    "canvaskit/chromium/canvaskit.js", "canvaskit/chromium/canvaskit.wasm",
]

shutil.rmtree(out, ignore_errors=True)
for name in FILES + [str(p.relative_to(web)) for p in (web / "assets").rglob("*")
                     if p.is_file() and p.name != "NOTICES"]:
    (out / name).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(web / name, out / name)

data = [{"path": p, "note": n, "code": (app / p).read_text()} for p, n in SOURCES]
# Keep the loader and build config, replace the default start-up call.
boot, n = re.subn(r"_flutter\.loader\.load\(\s*(\{.*?\})?\s*\);\s*$", "",
                  (web / "flutter_bootstrap.js").read_text(), flags=re.S)
assert n == 1, "flutter_bootstrap.js layout changed"
page = (root / "showcase/template.html").read_text()
page = page.replace("__SOURCES__", json.dumps(data).replace("<", "\\u003c"))
page = page.replace("__BOOTSTRAP__", boot.replace("</script", "<\\/script"))
(out / "taskflow.html").write_text(page)
(out / "files.json").write_text(json.dumps(sorted(
    str(p.relative_to(out)) for p in out.rglob("*")
    if p.is_file() and p.name not in ("taskflow.html", "files.json"))))
