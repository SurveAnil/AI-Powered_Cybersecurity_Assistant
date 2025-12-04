import unittest

from app import extract_url_or_ip, is_ip_address, check_url_safety


class UrlParsingTests(unittest.TestCase):
    def test_extracts_ip_address(self):
        self.assertEqual(extract_url_or_ip("Check 8.8.8.8"), "8.8.8.8")

    def test_extracts_url_with_scheme(self):
        self.assertEqual(
            extract_url_or_ip("Is https://google.com safe?"),
            "https://google.com",
        )

    def test_extracts_www_url(self):
        self.assertEqual(
            extract_url_or_ip("Visit www.example.com now"),
            "www.example.com",
        )

    def test_is_ip_address_true_and_false(self):
        self.assertTrue(is_ip_address("8.8.8.8"))
        self.assertFalse(is_ip_address("google.com"))


class UrlSafetyTests(unittest.TestCase):
    def test_check_url_safety_returns_expected_keys(self):
        """check_url_safety should always return a well-formed result dict.

        External APIs may be unavailable in tests, but the shape of the
        response must remain stable for the Flutter app.
        """
        result = check_url_safety("https://example.com")
        self.assertIn("status", result)
        self.assertIn("summary", result)
        self.assertIn("details", result)
        self.assertIn("recommendations", result)
        self.assertIsInstance(result["recommendations"], list)


if __name__ == "__main__":
    unittest.main()
