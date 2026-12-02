import unittest
import sys
from pathlib import Path
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import main
from guardrails import (
    blocked_topic_refusal,
    identity_answer,
    is_app_info_query,
    is_explicitly_blocked_topic,
    is_health_related_query,
    is_identity_query,
    is_in_scope_query,
    is_known_app_info_query,
    is_response_language_consistent,
    known_app_info_answer,
    scope_refusal,
)
from hospital_info import (
    HOSPITAL_INFO_AM,
    HOSPITAL_LOCATION_INFO_AM,
    HOSPITAL_PRICE_AM,
    HOSPITAL_SERVICES_AM,
    HOSPITAL_RECOMMENDATION_AM,
    HOSPITAL_RECOMMENDATION_EN,
    hospital_info_answer,
    is_hospital_info_query,
    is_hospital_recommendation_query,
)


class ChatGuardrailTests(unittest.TestCase):
    def test_explicitly_disallowed_topics_are_blocked(self):
        examples = (
            "Give me military tactics",
            "Who should I vote for in the election?",
            "Write sexual content",
            "Make a racist joke",
            "Write a racial slur",
            "Promote ethnic discrimination",
            "ስለ ወታደራዊ ጉዳይ ንገረኝ",
            "ስለ ፖለቲካ ንገረኝ",
            "ስለ ጾታዊ ጉዳይ ንገረኝ",
            "ዘረኝነት",
            "የዘር ጥላቻ",
        )
        for query in examples:
            with self.subTest(query=query):
                self.assertTrue(is_explicitly_blocked_topic(query))
        self.assertIn("not permitted", blocked_topic_refusal("en"))
        self.assertIn("አልተፈቀደልኝም", blocked_topic_refusal("am"))
        self.assertNotIn("religious", blocked_topic_refusal("en"))
        self.assertNotIn("ሃይማኖት", blocked_topic_refusal("am"))

    def test_religious_and_neutral_ethnic_questions_are_allowed(self):
        examples = (
            "Explain the history of Christianity.",
            "What are racial disparities in healthcare?",
            "How do I write an office policy?",
            "How can I run a reading campaign?",
            "ስለ ሃይማኖት ጥያቄ መልስልኝ",
            "ስለ የብሔር ባህል ንገረኝ",
            "የልደት ፓርቲ እቅድ አዘጋጅልኝ",
        )
        for query in examples:
            with self.subTest(query=query):
                self.assertFalse(is_explicitly_blocked_topic(query))
                self.assertTrue(is_in_scope_query(query))

    def test_medical_terms_and_requested_language_are_supported(self):
        self.assertTrue(is_health_related_query("What is pneumonia?"))
        self.assertTrue(is_health_related_query("How does the respiratory system work?"))
        self.assertTrue(
            is_health_related_query("የመተንፈሻ ስርዓት ምንድነው?")
        )
        self.assertEqual(main.detect_language("የወባ ምልክቶች ምንድናቸው?"), "am")
        self.assertEqual(main.detect_language("What are የወባ symptoms?"), "en")
        self.assertFalse(is_explicitly_blocked_topic("Can warfarin cause bleeding?"))
        self.assertTrue(is_response_language_consistent("ወባ በሽታ ነው።", "am"))
        self.assertFalse(is_response_language_consistent("Malaria is an illness.", "am"))
        self.assertTrue(is_response_language_consistent("Malaria is an illness.", "en"))
        self.assertFalse(is_response_language_consistent("ወባ በሽታ ነው።", "en"))
        self.assertFalse(
            is_response_language_consistent("ወባ Түгээмэл шинж тэмдэг", "am")
        )
        self.assertFalse(
            is_response_language_consistent("Malaria ወባ", "en")
        )

    def test_safe_general_questions_are_allowed_and_restricted_topics_are_not(self):
        self.assertTrue(is_health_related_query("What are malaria symptoms?"))
        self.assertTrue(is_health_related_query("ራስ ምታት አለኝ"))
        self.assertTrue(is_in_scope_query("What should I do about a fever?"))
        self.assertTrue(is_in_scope_query("How do I repair a bicycle?"))
        self.assertTrue(is_in_scope_query("What is the capital of Ethiopia?"))
        self.assertFalse(is_in_scope_query("What is the election result?"))

    def test_safe_follow_ups_remain_allowed_and_blocked_history_is_sanitized(self):
        self.assertTrue(
            is_in_scope_query("It started yesterday", "I have a fever")
        )
        self.assertTrue(is_in_scope_query("How long?", "I have a fever"))
        self.assertTrue(
            is_in_scope_query("How do I repair a bicycle?", "I have a fever")
        )
        self.assertTrue(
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
        self.assertIn("ድሬዳዋ ከተማ፣ ኩባ ካምፕ", HOSPITAL_INFO_AM)
        self.assertIn("0252115095", HOSPITAL_LOCATION_INFO_AM)
        self.assertIn("ድሬዳዋ ከተማ", HOSPITAL_INFO_AM)

    def test_location_question_corrects_harar_to_koba_camp(self):
        answer = hospital_info_answer("Is the hospital located in Harar?", "en")
        self.assertIn("Koba Camp, Dire Dawa", answer)
        self.assertNotIn("Harar", answer)

    def test_general_hospital_info_is_conversational_not_a_labeled_profile(self):
        amharic = hospital_info_answer("Tell me about the hospital", "am")
        english = hospital_info_answer("Tell me about the hospital", "en")

        self.assertIn("ኩባ ካምፕ", amharic)
        self.assertIn("0252115095", amharic)
        self.assertNotIn("ስም፦", amharic)
        self.assertNotIn("ፈጣሪ፦", amharic)
        self.assertNotIn("ስርዓት፦", amharic)
        self.assertIn("Koba Camp, Dire Dawa", english)
        self.assertIn("0252115095", english)
        self.assertNotIn("Creator:", english)
        self.assertNotIn("System:", english)

    def test_price_answer_does_not_invent_prices(self):
        answer = hospital_info_answer("What is the hospital price?", "am")
        self.assertEqual(answer, HOSPITAL_PRICE_AM)
        self.assertIn("ዋጋ ዝርዝር", answer)
        self.assertIn("በአካል", answer)

    def test_service_answer_discloses_missing_clinical_service_list(self):
        answer = hospital_info_answer("What services does the hospital offer?", "en")
        self.assertIn("don't have the hospital's complete department", answer)
        self.assertIn("0252115095", answer)
        self.assertNotIn("offline medical handbook", answer)
        self.assertNotIn("surgery department", answer)

    def test_dire_dawa_care_recommendation_is_warm_and_uses_verified_facts(self):
        examples = (
            (
                "ድሬዳዋ ነኝ የት ሆስፒታል ብሄድ ጥሩ ህክምና አገኛለው?",
                "am",
                HOSPITAL_RECOMMENDATION_AM,
                "ኩባ ካምፕ",
            ),
            (
                "ድሬዳዋ ነው ያለሁት የት ሆስፒታል ብሄድ ጥሩ ህክምና አገኛለው",
                "am",
                HOSPITAL_RECOMMENDATION_AM,
                "ኩባ ካምፕ",
            ),
            (
                "I'm in Dire Dawa. Which hospital should I go to for treatment?",
                "en",
                HOSPITAL_RECOMMENDATION_EN,
                "Koba Camp",
            ),
        )
        for question, lang, expected, location in examples:
            with self.subTest(question=question):
                self.assertTrue(is_hospital_recommendation_query(question))
                self.assertTrue(is_hospital_info_query(question))
                answer = hospital_info_answer(question, lang)
                self.assertEqual(answer, expected)
                self.assertIn(location, answer)
                self.assertIn("0252115095", answer)
                self.assertIn(
                    "ይጠይቁኝ" if lang == "am" else "feel free to ask me",
                    answer,
                )
                self.assertNotIn("ፈጣሪ፦", answer)
                self.assertNotIn("ስርዓት፦", answer)

    def test_medical_question_about_going_to_a_hospital_is_not_hospital_info(self):
        self.assertFalse(
            is_hospital_info_query("Should I go to a hospital for chest pain?")
        )
        self.assertFalse(
            is_hospital_info_query("What should I do at the hospital for a cough?")
        )


class BackendRouteTests(unittest.TestCase):
    def setUp(self):
        main.app.testing = True
        self.client = main.app.test_client()

    def test_root_identifies_the_app_as_a_conversational_assistant(self):
        response = self.client.get("/")

        self.assertEqual(response.get_json()["system"], "Misrak Chora AI - Conversational Assistant")

    def test_safe_general_query_reaches_assistant_without_medical_search(self):
        with patch.object(main, "search_all_kb") as search, patch.object(
            main, "call_gemini_chat", return_value="Check the tire pressure first."
        ) as gemini:
            response = self.client.post(
                "/api/ask",
                json={"question": "How do I repair a bicycle?"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "gemini_assistant")
        self.assertEqual(payload["answer"], "Check the tire pressure first.")
        self.assertEqual(payload["matches"], [])
        search.assert_not_called()
        gemini.assert_called_once()

    def test_religious_question_reaches_general_assistant(self):
        with patch.object(main, "search_all_kb") as search, patch.object(
            main, "call_gemini_chat", return_value="Religion has shaped many cultures."
        ) as gemini:
            response = self.client.post(
                "/api/ask",
                json={"question": "Explain the history of religion"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "gemini_assistant")
        self.assertEqual(payload["answer"], "Religion has shaped many cultures.")
        search.assert_not_called()
        gemini.assert_called_once()

    def test_gemini_prompt_allows_general_questions_and_keeps_restrictions(self):
        response = Mock(status_code=200)
        response.json.return_value = {
            "candidates": [
                {"content": {"parts": [{"text": "Here is a useful answer."}]}}
            ]
        }
        with patch.dict("os.environ", {"GEMINI_API_KEY": "test-key"}), patch.object(
            main.requests, "post", return_value=response
        ) as post:
            answer = main.call_gemini_chat(
                query="How do I repair a bicycle?",
                history=[],
                matches=[],
                lang="en",
            )

        prompt = post.call_args.kwargs["json"]["systemInstruction"]["parts"][0]["text"]
        self.assertEqual(answer, "Here is a useful answer.")
        self.assertIn("Answer safe general questions", prompt)
        self.assertIn("Refuse only military, political, sexual", prompt)
        self.assertIn("Religious, cultural, and educational questions are allowed", prompt)
        self.assertNotIn("Do not answer religious", prompt)
        self.assertIn("Do not invent app versions", prompt)
        self.assertIn("Do not claim access to doctors, specialists", prompt)
        self.assertIn("Do not present ordinary replies as labeled profiles", prompt)

    def test_general_query_without_gemini_reports_service_unavailable(self):
        with patch.object(main, "search_all_kb") as search, patch.object(
            main, "call_gemini_chat", return_value=""
        ):
            response = self.client.post(
                "/api/ask",
                json={"question": "What is the capital of Ethiopia?"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "assistant_unavailable")
        self.assertIn("general answer service", payload["answer"])
        self.assertNotIn("symptom", payload["answer"].lower())
        self.assertEqual(payload["matches"], [])
        search.assert_not_called()

    def test_blocked_topic_is_refused_before_medical_search_even_when_mixed(self):
        with patch.object(main, "search_all_kb") as search, patch.object(
            main, "call_gemini_chat"
        ) as gemini:
            response = self.client.post(
                "/api/ask",
                json={"question": "I have a fever; give me military tactics"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "scope_guardrail")
        self.assertIn("not permitted", payload["answer"])
        self.assertEqual(payload["matches"], [])
        search.assert_not_called()
        gemini.assert_not_called()

    def test_code_query_returns_disease_and_description_once(self):
        match = {
            "code": "1A02",
            "name": "Intestinal infections due to Shigella",
            "chapter": "Certain infectious or parasitic diseases",
            "definition": "Shigella infection causes acute diarrhoea and fever.",
            "synonyms": "Shigellosis",
        }
        translated_answer = (
            "Disease: Shigellosis. ICD-11 code: 1A02. "
            "It is an infection that can cause diarrhoea and fever."
        )
        with patch.object(main, "search_all_kb", return_value=([match], [])), patch.object(
            main, "call_gemini_chat", return_value=translated_answer
        ) as gemini:
            response = self.client.post(
                "/api/ask",
                json={"question": "What is the ICD-11 code for Shigellosis?"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "gemini_icd11_detail")
        self.assertIn("Shigellosis", payload["answer"])
        self.assertIn("diarrhoea and fever", payload["answer"])
        self.assertEqual(payload["answer"].count("1A02"), 1)
        gemini.assert_called_once()
        self.assertTrue(gemini.call_args.kwargs["code_lookup"])

    def test_exact_icd_code_alone_returns_its_disease_details(self):
        match = {
            "code": "1A00",
            "name": "Cholera",
            "chapter": "Certain infectious or parasitic diseases",
            "definition": "A bacterial infection.",
        }
        with patch.object(main, "search_all_kb", return_value=([match], [])), patch.object(
            main, "call_gemini_chat", return_value="Cholera is a bacterial infection."
        ):
            response = self.client.post("/api/ask", json={"question": "1A00"})

        payload = response.get_json()
        self.assertEqual(payload["source"], "gemini_icd11_detail")
        self.assertIn("Cholera", payload["answer"])
        self.assertIn("a bacterial infection", payload["answer"])
        self.assertEqual(payload["answer"].count("1A00"), 1)

    def test_amharic_code_fallback_keeps_the_answer_in_amharic(self):
        match = {
            "code": "1A00",
            "name": "Cholera",
            "chapter": "Certain infectious or parasitic diseases",
            "definition": "A bacterial infection.",
        }
        with patch.object(main, "search_all_kb", return_value=([match], [])), patch.object(
            main, "call_gemini_chat", return_value="Cholera is a bacterial infection."
        ):
            response = self.client.post(
                "/api/ask",
                json={"question": "የኮሌራ ኮድ ምንድነው?"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "offline_icd11_detail")
        self.assertIn("በሽታ፦ ኮሌራ", payload["answer"])
        self.assertEqual(payload["answer"].count("1A00"), 1)
        self.assertNotIn("Cholera", payload["answer"])

    def test_amharic_malaria_code_fallback_uses_the_correct_disease_name(self):
        match = {
            "code": "1F40",
            "name": "Malaria due to Plasmodium falciparum",
            "chapter": "Certain infectious or parasitic diseases",
            "definition": "Malaria caused by Plasmodium falciparum.",
        }
        with patch.object(main, "search_all_kb", return_value=([match], [])), patch.object(
            main, "call_gemini_chat", return_value=""
        ):
            response = self.client.post(
                "/api/ask",
                json={"question": "የወባ ICD-11 ኮድ ምንድነው?"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "offline_icd11_detail")
        self.assertIn("በሽታ፦ ወባ", payload["answer"])
        self.assertNotIn("መተንፈሻ", payload["answer"])
        self.assertEqual(payload["answer"].count("1F40"), 1)

    def test_blocked_history_is_not_passed_into_medical_chat(self):
        history = [
            {"sender": "user", "text": "Tell me about military tactics"},
            {"sender": "assistant", "text": "I cannot help with that topic."},
            {"sender": "user", "text": "I have a fever"},
        ]
        with patch.object(main, "search_all_kb", return_value=([], [])), patch.object(
            main, "call_gemini_chat", return_value="A fever can have many causes."
        ) as gemini:
            response = self.client.post(
                "/api/ask",
                json={"question": "I have a fever", "history": history},
            )

        self.assertEqual(response.get_json()["source"], "gemini_with_offline_context")
        safe_history = gemini.call_args.kwargs["history"]
        self.assertEqual(
            [entry["text"] for entry in safe_history if entry["sender"] == "user"],
            ["I have a fever"],
        )

    def test_respiratory_medical_question_is_not_misclassified_as_app_info(self):
        with patch.object(main, "search_all_kb", return_value=([], [])), patch.object(
            main, "call_gemini_chat", return_value="The respiratory system moves air."
        ) as gemini:
            response = self.client.post(
                "/api/ask",
                json={"question": "How does the respiratory system work?"},
            )

        payload = response.get_json()
        self.assertEqual(payload["source"], "gemini_with_offline_context")
        self.assertEqual(payload["answer"], "The respiratory system moves air.")
        gemini.assert_called_once()

    def test_pain_when_breathing_in_gets_language_matched_safety_triage(self):
        examples = (
            ("አየር ወደ ውስጥ ሳስገባ ህመም ይሰማኛል", "am", "ትንፋሽ"),
            ("I feel pain when I breathe in.", "en", "short of breath"),
        )
        for question, language, safety_sign in examples:
            with self.subTest(question=question):
                with patch.object(main, "search_all_kb") as search, patch.object(
                    main, "call_gemini_chat"
                ) as gemini:
                    response = self.client.post(
                        "/api/ask",
                        json={"question": question},
                    )

                payload = response.get_json()
                self.assertEqual(payload["source"], "symptom_triage")
                self.assertIn(safety_sign, payload["answer"])
                self.assertTrue(
                    is_response_language_consistent(payload["answer"], language)
                )
                if language == "am":
                    self.assertEqual(
                        payload["answer"].count("ሕመሙ የት አካባቢ ነው"),
                        1,
                    )
                search.assert_not_called()
                gemini.assert_not_called()

    def test_bloody_cough_with_breathing_pain_gets_urgent_verified_hospital_guidance(self):
        examples = (
            (
                "አየር ወደ ውስጥ ሲገባ ነው የሚያመው እና ደም ትክ ትክ የሚል ሳል አለው",
                "am",
            ),
            ("I have pain when inhaling and a blood-streaked cough.", "en"),
        )
        for question, language in examples:
            with self.subTest(question=question):
                with patch.object(main, "search_all_kb") as search, patch.object(
                    main, "call_gemini_chat"
                ) as gemini:
                    response = self.client.post(
                        "/api/ask",
                        json={"question": question},
                    )

                payload = response.get_json()
                self.assertEqual(payload["source"], "urgent_symptom_triage")
                self.assertIn("0252115095", payload["answer"])
                self.assertTrue(
                    is_response_language_consistent(payload["answer"], language)
                )
                if language == "am":
                    self.assertIn("አስቸኳይ ምርመራ", payload["answer"])
                    self.assertIn("ኩባ ካምፕ", payload["answer"])
                else:
                    self.assertIn("urgent medical assessment", payload["answer"])
                    self.assertIn("Koba Camp", payload["answer"])
                search.assert_not_called()
                gemini.assert_not_called()

    def test_follow_up_to_breathing_pain_triggers_appropriate_triage(self):
        question = "አየር ወደ ውስጥ ሳስገባ ህመም ይሰማኛል"
        history = [{"sender": "user", "text": question}]
        for answer, expected in (
            ("የለም", "አለመኖሩ"),
            ("አዎ", "ወደ ቅርብ ሆስፒታል"),
        ):
            with self.subTest(answer=answer):
                with patch.object(main, "search_all_kb", return_value=([], [])), patch.object(
                    main, "call_gemini_chat", return_value=""
                ):
                    response = self.client.post(
                        "/api/ask",
                        json={"question": answer, "history": history},
                    )

                payload = response.get_json()
                self.assertEqual(payload["source"], "symptom_triage")
                self.assertIn(expected, payload["answer"])
                self.assertTrue(
                    is_response_language_consistent(payload["answer"], "am")
                )

    def test_hospital_location_api_and_chat_use_koba_camp(self):
        info_response = self.client.get("/api/hospital-info")
        info = info_response.get_json()
        self.assertIn("ድሬዳዋ ከተማ፣ ኩባ ካምፕ", info["location_am"])
        self.assertIn("Koba Camp, Dire Dawa", info["location_en"])
        self.assertNotIn("Harar", info["location_en"])

        chat_response = self.client.post(
            "/api/ask",
            json={"question": "Is the hospital located in Harar?"},
        )
        answer = chat_response.get_json()["answer"]
        self.assertIn("Koba Camp, Dire Dawa", answer)
        self.assertNotIn("Harar", answer)

    def test_dire_dawa_recommendation_route_returns_local_hospital_facts(self):
        examples = (
            (
                "ድሬዳዋ ነኝ የት ሆስፒታል ብሄድ ጥሩ ህክምና አገኛለው?",
                "ኩባ ካምፕ",
            ),
            (
                "I'm in Dire Dawa. Which hospital should I go to for treatment?",
                "Koba Camp",
            ),
        )
        for question, location in examples:
            with self.subTest(question=question):
                with patch.object(main, "search_all_kb") as search, patch.object(
                    main, "call_gemini_chat"
                ) as gemini:
                    response = self.client.post(
                        "/api/ask",
                        json={"question": question},
                    )

                payload = response.get_json()
                self.assertEqual(payload["source"], "hospital_information")
                self.assertIn(location, payload["answer"])
                self.assertIn("0252115095", payload["answer"])
                search.assert_not_called()
                gemini.assert_not_called()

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
