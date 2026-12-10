import os
import sys
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import main


class LanguageSupportTests(unittest.TestCase):
    def setUp(self):
        main.app.testing = True
        self.client = main.app.test_client()

    def test_selected_non_english_language_is_not_silently_returned_in_english(self):
        response = self.client.post(
            "/api/ask",
            json={
                "question": "I have a fever",
                "language": "ti",
                "ai_data_consent": False,
            },
        )

        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.get_json()["error"], "language_service_not_configured")
        self.assertIn("ቋንቋ", response.get_json()["answer"])

    def test_unrecognized_language_code_is_rejected(self):
        response = self.client.post(
            "/api/ask",
            json={"question": "What are malaria symptoms?", "language": "xx"},
        )

        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.get_json()["error"], "unsupported_language")

    def test_hospital_info_endpoint_includes_both_location_languages(self):
        response = self.client.get("/api/hospital-info")

        self.assertEqual(response.status_code, 200)
        info = response.get_json()
        self.assertEqual(info["location_en"], "Koba Camp, Dire Dawa, Ethiopia")
        self.assertEqual(info["location_am"], "ድሬዳዋ ኩባ ካምፕ")
        self.assertEqual(info["phone"], "0252115095")

    def test_hospital_location_query_returns_location_without_gemini(self):
        response = self.client.post(
            "/api/ask",
            json={
                "question": "Where is East Command Level 3 Hospital?",
                "language": "en",
                "ai_data_consent": False,
            },
        )

        self.assertEqual(response.status_code, 200)
        self.assertIn("Koba Camp, Dire Dawa, Ethiopia", response.get_json()["answer"])

    def test_medical_question_mentioning_hospital_is_not_routed_to_location_info(self):
        response = self.client.post(
            "/api/ask",
            json={
                "question": "Should I go to a hospital for chest pain?",
                "language": "en",
                "ai_data_consent": False,
            },
        )

        self.assertEqual(response.status_code, 200)
        self.assertNotIn("Koba Camp, Dire Dawa, Ethiopia", response.get_json()["answer"])

    def test_gemini_is_not_called_without_explicit_consent(self):
        with patch.dict(os.environ, {"GEMINI_API_KEY": "test-key"}):
            with patch.object(main.requests, "post") as post:
                response = self.client.post(
                    "/api/ask",
                    json={
                        "question": "What are malaria symptoms?",
                        "language": "en",
                        "ai_data_consent": False,
                    },
                )

        self.assertEqual(response.status_code, 200)
        post.assert_not_called()

    def test_consented_gemini_request_uses_the_selected_language(self):
        fake_response = Mock()
        fake_response.json.return_value = {
            "candidates": [
                {"content": {"parts": [{"text": "ሕማም ወባ እዩ።"}]}}
            ]
        }
        with patch.dict(os.environ, {"GEMINI_API_KEY": "test-key"}):
            with patch.object(
                main.requests, "post", return_value=fake_response
            ) as post:
                response = self.client.post(
                    "/api/ask",
                    json={
                        "question": "What are malaria symptoms?",
                        "language": "ti",
                        "ai_data_consent": True,
                    },
                )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["answer"], "ሕማም ወባ እዩ።")
        request_payload = post.call_args.kwargs["json"]
        self.assertIn(
            "Tigrinya",
            request_payload["systemInstruction"]["parts"][0]["text"],
        )
        self.assertEqual(
            post.call_args.kwargs["headers"]["x-goog-api-key"], "test-key"
        )


if __name__ == "__main__":
    unittest.main()
