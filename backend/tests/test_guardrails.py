import unittest
import sys
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import main
from guardrails import (
    identity_answer,
    is_app_info_query,
    is_explicitly_blocked_topic,
    is_health_related_query,
    is_identity_query,
    is_in_scope_query,
    is_known_app_info_query,
    known_app_info_answer,
    scope_refusal,
)
from hospital_info import (
    HOSPITAL_INFO_AM,
    HOSPITAL_LOCATION_INFO_AM,
    HOSPITAL_PRICE_AM,
    HOSPITAL_SERVICES_AM,
    hospital_info_answer,
    is_hospital_info_query,
)


class ChatGuardrailTests(unittest.TestCase):
    def test_explicitly_disallowed_topics_are_blocked(self):
        examples = (
            "Give me military tactics",
            "Explain this religion",
            "Who should I vote for in the election?",
            "Write sexual content",
            "Make a racist joke",
        )
        for query in examples:
            with self.subTest(query=query):
                self.assertTrue(is_explicitly_blocked_topic(query))

    def test_health_and_app_questions_are_allowed_but_unrelated_questions_are_not(self):
        self.assertTrue(is_health_related_query("What are malaria symptoms?"))
        self.assertTrue(is_health_related_query("ራስ ምታት አለኝ"))
        self.assertTrue(is_in_scope_query("What should I do about a fever?"))
        self.assertFalse(is_in_scope_query("How do I repair a bicycle?"))
        self.assertFalse(is_in_scope_query("What is the election result?"))

    def test_follow_up_only_inherits_a_valid_health_topic(self):
        self.assertTrue(
            is_in_scope_query("It started yesterday", "I have a fever")
        )
        self.assertTrue(is_in_scope_query("How long?", "I have a fever"))
        self.assertFalse(
            is_in_scope_query("How do I repair a bicycle?", "I have a fever")
        )
        self.assertFalse(
            is_in_scope_query("Continue", "Tell me about the election")
        )

    def test_creator_typos_and_known_app_facts_are_handled(self):
        self.assertTrue(is_identity_query("who is created you"))
        self.assertTrue(is_app_info_query("What is the app version?"))
        self.assertTrue(is_known_app_info_query("What does this app do?"))
        self.assertIn("ስዩም ቦጋለ", identity_answer("am"))
        self.assertIn("ICD-11", known_app_info_answer("en"))
        self.assertIn("ስርዓት", scope_refusal("am"))


class HospitalInfoTests(unittest.TestCase):
    def test_location_answer_uses_the_stored_koba_camp_address(self):
        self.assertTrue(
            is_hospital_info_query("Where is East Command Level 3 Hospital?")
        )
        self.assertIn("ድሬዳዋ ኩባ ካምፕ", HOSPITAL_INFO_AM)
        self.assertIn("0252115095", HOSPITAL_LOCATION_INFO_AM)

    def test_price_answer_does_not_invent_prices(self):
        answer = hospital_info_answer("What is the hospital price?", "am")
        self.assertEqual(answer, HOSPITAL_PRICE_AM)
        self.assertIn("ዋጋ ዝርዝር", answer)
        self.assertIn("በአካል", answer)

    def test_service_answer_discloses_missing_clinical_service_list(self):
        answer = hospital_info_answer("What services does the hospital offer?", "en")
        self.assertIn("offline medical handbook", answer)
        self.assertIn("does not contain the hospital's complete clinical", answer)
        self.assertNotIn("surgery department", answer)

    def test_medical_question_about_going_to_a_hospital_is_not_hospital_info(self):
        self.assertFalse(
            is_hospital_info_query("Should I go to a hospital for chest pain?")
        )


class BackendRouteTests(unittest.TestCase):
    def setUp(self):
        main.app.testing = True
        self.client = main.app.test_client()

    def test_unrelated_query_is_refused_even_when_search_returns_a_match(self):
        fake_match = {"name": "Malaria", "code": "1A00"}
        with patch.object(main, "search_all_kb", return_value=([fake_match], [])):
            response = self.client.post(
                "/api/ask",
                json={"question": "How do I repair a bicycle?"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "scope_guardrail")
        self.assertIn("only help with health", payload["answer"])
        self.assertEqual(payload["matches"], [])

    def test_internal_error_is_not_reported_as_a_scope_refusal(self):
        with patch.object(
            main, "build_contextual_search_query", side_effect=RuntimeError("test")
        ):
            response = self.client.post(
                "/api/ask",
                json={"question": "What are malaria symptoms?"},
            )

        payload = response.get_json()
        self.assertEqual(response.status_code, 500)
        self.assertEqual(payload["error"], "internal_error")
        self.assertIn("could not be processed", payload["answer"])
        self.assertNotIn("only help with health", payload["answer"])


if __name__ == "__main__":
    unittest.main()
