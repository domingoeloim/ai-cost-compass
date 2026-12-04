import unittest

import project_scan


class ProjectScanTests(unittest.TestCase):
    def test_detects_known_stacks(self):
        self.assertEqual(project_scan.stack_for({"package.json", "src"}), ["TypeScript / JavaScript"])
        self.assertEqual(project_scan.stack_for({"Panel.qml", "manifest.json"})[0], "Omarchy / QML")
        self.assertEqual(project_scan.stack_for({"requirements.txt"}), ["Python"])

    def test_unknown_project_has_safe_fallback(self):
        self.assertEqual(project_scan.stack_for(set()), ["À identifier"])


if __name__ == "__main__":
    unittest.main()
