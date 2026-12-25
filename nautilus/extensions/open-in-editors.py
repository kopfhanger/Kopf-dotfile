# Nautilus right-click extension: Open in Zed / Open in Winc / Open in VS Code
#
# Works on both NixOS (with nautilus-python) and Arch/CachyOS (python-nautilus).
# Symlink to: ~/.local/share/nautilus-python/extensions/open-in-editors.py
# Then reload Nautilus with: nautilus -q

import shutil
from gi.repository import GLib, GObject, Nautilus

EDITORS = [
    ("Zed", ("zeditor", "zed")),
    ("Winc", ("winc",)),
    ("VS Code", ("code",)),
]


def _find_command(candidates):
    for name in candidates:
        cmd = shutil.which(name)
        if cmd:
            return cmd
    return None


def _extract_local_paths(files):
    paths = []
    for f in files:
        location = f.get_location()
        if location is None:
            continue
        path = location.get_path()
        if path:
            paths.append(path)
    return paths


class OpenInEditorsExtension(GObject.GObject, Nautilus.MenuProvider):
    def _launch(self, _menu, cmd, paths):
        GLib.spawn_async([cmd, *paths], flags=GLib.SpawnFlags.SEARCH_PATH)

    def _build_items(self, suffix, files, tip_template):
        paths = _extract_local_paths(files)
        if not paths:
            return []

        items = []
        for display_name, candidates in EDITORS:
            cmd = _find_command(candidates)
            if not cmd:
                continue
            item = Nautilus.MenuItem(
                name=f"OpenInEditors::{display_name}{suffix}",
                label=f"Open in {display_name}",
                tip=tip_template.format(name=display_name),
            )
            item.connect("activate", self._launch, cmd, paths)
            items.append(item)
        return items

    def get_file_items(self, *args):
        files = args[-1]
        return self._build_items("File", files, "Open selected item(s) in {name}")

    def get_background_items(self, *args):
        folder = args[-1]
        return self._build_items("Background", [folder], "Open current directory in {name}")
