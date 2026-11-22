"""Exercise qinda-sync's pin checks without touching Portage or the hub."""

from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
from pathlib import Path
from types import SimpleNamespace
import unittest


TOOL = Path(__file__).resolve().parents[1] / "tools/qinda-sync"
_loader = SourceFileLoader("qinda_sync", str(TOOL))
qinda_sync = module_from_spec(spec_from_loader("qinda_sync", _loader))
_loader.exec_module(qinda_sync)


def trees(in_repositories=(), installed=()):
    def tree(known):
        return SimpleNamespace(dbapi=SimpleNamespace(cpv_exists=lambda cpv: cpv in known))
    return {"porttree": tree(in_repositories), "vartree": tree(installed)}


class ForeignPinTests(unittest.TestCase):
    PIN = "dev-qt/qtwebengine-6.11.1"

    def test_version_a_repository_carries_is_available(self):
        self.assertTrue(qinda_sync.pin_available(self.PIN, trees(in_repositories={self.PIN})))

    def test_installed_version_its_repository_dropped_is_available(self):
        self.assertTrue(qinda_sync.pin_available(
            self.PIN, trees(in_repositories={"dev-qt/qtwebengine-6.11.3"}, installed={self.PIN})))

    def test_version_neither_carried_nor_installed_stops_the_run(self):
        self.assertFalse(qinda_sync.pin_available(
            self.PIN, trees(in_repositories={"dev-qt/qtwebengine-6.11.3"},
                            installed={"dev-qt/qtwebengine-6.11.3"})))


if __name__ == "__main__":
    unittest.main()
