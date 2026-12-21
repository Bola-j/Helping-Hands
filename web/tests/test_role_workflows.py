"""Browser-level client/API contract scenarios using fictional, isolated API responses.

The tests exercise the built React app through Playwright and a deterministic HTTP
boundary. Backend authorization and antiforgery enforcement are covered separately
by the API integration suite.
"""
import json
import os
import unittest
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


BENEFICIARY = {
    "id": "11111111-1111-4111-8111-111111111111", "displayName": "Fictional Beneficiary",
    "email": "beneficiary@example.invalid", "roles": ["Beneficiary"],
}
CHARITY = {
    "id": "22222222-2222-4222-8222-222222222222", "displayName": "Fictional Representative",
    "email": "charity@example.invalid", "roles": ["RecipientRepresentative"],
}
COORDINATOR = {
    "id": "33333333-3333-4333-8333-333333333333", "displayName": "Fictional Coordinator",
    "email": "coordinator@example.invalid", "roles": ["Coordinator"],
}
REQUEST_ID = "44444444-4444-4444-8444-444444444444"
NEED_ID = "55555555-5555-4555-8555-555555555555"
OUTCOME_ID = "66666666-6666-4666-8666-666666666666"
VERSION = "77777777-7777-4777-8777-777777777777"
EVIDENCE_ID = "88888888-8888-4888-8888-888888888888"
REQUESTER_ID = "99999999-9999-4999-8999-999999999999"
BROWSER_ARGS = [
    '--no-proxy-server',
    '--host-resolver-rules=MAP localhost 127.0.0.1,MAP *.localhost 127.0.0.1',
]


class ThirdPartyRequesterApi:
    """Isolated fictional boundary for the third-party requester browser journey."""
    def __init__(self):
        self.user = None
        self.calls = []
        self.intake_attempts = []
        self.intakes = []
        self.feedback = []
        self.unavailable = set()
        self.fail_feedback_with_conflict = False
        self.fail_first_intake = True
        self.version = VERSION
        self.request_status = "Completed"

    def handle(self, route):
        request = route.request
        path = urlsplit(request.url).path
        body = None
        if request.method == "POST" and "application/json" in request.headers.get("content-type", ""):
            body = json.loads(request.post_data or "null")
        call = {"method": request.method, "path": path, "headers": request.headers, "body": body}
        self.calls.append(call)

        if path in self.unavailable:
            self.reply(route, 503, {"title": "Fictional service unavailable"})
        elif path == "/api/v1/auth/me" and request.method == "GET":
            self.reply(route, 200, self.user) if self.user else self.reply(route, 401, {"title": "Unauthorized"})
        elif path == "/api/v1/auth/antiforgery" and request.method == "GET":
            route.fulfill(status=200, json={"requestToken": "fictional-csrf-token", "headerName": "X-CSRF-TOKEN"},
                          headers={"Set-Cookie": "hh-csrf=fictional-cookie; Path=/; SameSite=Strict"})
        elif path == "/api/v1/auth/register/requester" and request.method == "POST":
            self.reply(route, 201, {"accountId": REQUESTER_ID, "displayName": body["displayName"], "email": body["email"]})
        elif path == "/api/v1/auth/login" and request.method == "POST":
            self.user = {"id": REQUESTER_ID, "displayName": body["email"].split("@")[0], "email": body["email"], "roles": ["ThirdPartyRequester"]}
            route.fulfill(status=204, headers={"Set-Cookie": "hh-session=fictional; Path=/; HttpOnly; SameSite=Strict"})
        elif path == "/api/v1/auth/logout" and request.method == "POST":
            self.user = None
            route.fulfill(status=204)
        elif path == "/api/v1/catalog/current" and request.method == "GET":
            self.reply(route, 200, {"items": [{"standardVersionId": "99999999-9999-4999-8999-999999999999",
                "categoryCode": "GOODS", "serviceName": "Fictional food parcel", "standardName": "Weekly parcel",
                "standardVersionNumber": 1, "serviceVersionNumber": 1, "components": []}], "nextCursor": None})
        elif path == "/api/v1/requester/intakes" and request.method == "POST":
            self.intake_attempts.append(call)
            if self.fail_first_intake:
                self.fail_first_intake = False
                route.abort("failed")
            else:
                if not self.intakes:
                    self.intakes.append({"id": "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa", "reference": "REQ-TP-0001", "status": "Completed", "createdAt": "2026-12-17T09:00:00Z", "version": self.version})
                self.reply(route, 201, {"id": self.intakes[0]["id"], "reference": self.intakes[0]["reference"]})
        elif path.endswith("/prior-help-attachments") and request.method == "POST":
            self.reply(route, 201, {"id": EVIDENCE_ID, "originalName": "fictional-prior-help.pdf", "mediaType": "application/pdf", "sizeBytes": 20})
        elif path == "/api/v1/requester/requests" and request.method == "GET":
            self.reply(route, 200, self.intakes)
        elif path.endswith("/progress") and request.method == "GET" and "/requester/requests/" in path:
            self.reply(route, 200, self.progress())
        elif path.endswith("/feedback") and request.method == "POST":
            if self.fail_feedback_with_conflict:
                self.fail_feedback_with_conflict = False
                self.reply(route, 409, {"title": "Fictional version conflict"})
            else:
                self.feedback.append(body)
                self.version = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb"
                if body["choice"] == "Disputed":
                    self.request_status = "Open"
                self.reply(route, 201, {"id": "cccccccc-cccc-4ccc-8ccc-cccccccccccc", "version": self.version})
        elif path == f"/api/v1/attachments/{EVIDENCE_ID}/content" and request.method == "GET":
            route.fulfill(status=200, body=b"fictional-cleared-evidence", content_type="application/pdf",
                          headers={"Cache-Control": "no-store"})
        else:
            self.reply(route, 404, {"title": "Not found"})

    def progress(self):
        return {"request": {"id": "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa", "reference": "REQ-TP-0001", "status": self.request_status,
                             "description": "Fictional support request", "version": self.version},
                "needs": [{"id": "dddddddd-dddd-4ddd-8ddd-dddddddddddd", "serviceName": "Fictional food parcel", "standardName": "Weekly parcel", "quantity": 2, "status": "Completed"}],
                "priorHelp": {"priorHelpDescription": "Fictional prior support", "priorHelpQuantity": 1, "priorHelpDate": "2026-11-30"},
                "priorHelpFiles": [{"id": EVIDENCE_ID, "originalName": "fictional-prior-help.pdf", "mediaType": "application/pdf", "sizeBytes": 20}],
                "reports": [{"id": OUTCOME_ID, "reference": "OUT-TP-0001", "description": "Two parcels delivered", "reportedQuantity": 2, "status": "Accepted", "needId": None, "organization": "Fictional approved charity", "hasOpenDispute": False}],
                "files": [{"id": EVIDENCE_ID, "outcomeId": OUTCOME_ID, "originalName": "fictional-cleared-evidence.pdf", "mediaType": "application/pdf", "sizeBytes": 28}],
                "feedback": [{"id": "cccccccc-cccc-4ccc-8ccc-cccccccccccc", "outcomeId": OUTCOME_ID, "choice": self.feedback[-1]["choice"], "reason": self.feedback[-1]["reason"], "createdAt": "2026-12-17T10:00:00Z", "resolvedAt": None}] if self.feedback else [],
                "history": [{"action": "Submitted", "occurredAt": "2026-12-17T09:00:00Z"}, {"action": "RequestClosed", "occurredAt": "2026-12-17T09:30:00Z"}]}

    @staticmethod
    def reply(route, status, body):
        route.fulfill(status=status, json=body)


class BrowserApi:
    def __init__(self, user=None):
        self.user = user
        self.login_users = {item["email"]: item for item in (BENEFICIARY, CHARITY, COORDINATOR)}
        self.calls = []
        self.unavailable = set()
        self.forbid_request_list = False
        self.outcome_status = "Submitted"
        self.request_status = "Open"
        self.history = []
        self.need_status = "Accepted"
        self.clarification_conflict = False
        self.is_multi_need = True

    def handle(self, route):
        request = route.request
        path = urlsplit(request.url).path
        call = {"method": request.method, "path": path, "headers": request.headers,
                "body": json.loads(request.post_data or "null") if request.method == "POST" else None}
        self.calls.append(call)
        if path in self.unavailable:
            route.abort("failed")
        elif request.method == "GET" and path == "/api/v1/auth/me":
            self.reply(route, 200, self.user) if self.user else self.reply(route, 401, {"title": "Unauthorized"})
        elif request.method == "GET" and path == "/api/v1/auth/antiforgery":
            route.fulfill(status=200, json={"requestToken": "fictional-csrf-token", "headerName": "X-CSRF-TOKEN"},
                          headers={"Set-Cookie": "hh-csrf=fictional-cookie; Path=/; SameSite=Strict"})
        elif request.method == "POST" and path == "/api/v1/auth/login":
            self.user = self.login_users.get(call["body"].get("email"), COORDINATOR)
            route.fulfill(status=204, headers={"Set-Cookie": "hh-session=fictional; Path=/; HttpOnly; SameSite=Strict"})
        elif request.method == "POST" and path == "/api/v1/auth/logout":
            self.user = None
            route.fulfill(status=204)
        elif request.method == "GET" and path == "/api/v1/beneficiaries":
            self.reply(route, 200, [{"id": BENEFICIARY["id"], "reference": "BEN-DEMO", "displayName": BENEFICIARY["displayName"], "isFamily": False}])
        elif request.method == "GET" and path == "/api/v1/catalog/current":
            self.reply(route, 200, {"items": [{"standardVersionId": "99999999-9999-4999-8999-999999999999",
                "categoryCode": "GOODS", "serviceName": "Fictional food parcel", "standardName": "Weekly parcel",
                "standardVersionNumber": 1, "serviceVersionNumber": 1, "components": []}], "nextCursor": None})
        elif request.method == "POST" and path == "/api/v1/requests":
            self.reply(route, 201, {"reference": "REQ-DEMO-001", "status": "Submitted"})
        elif request.method == "GET" and path == "/api/v1/requests":
            if self.forbid_request_list:
                self.reply(route, 403, {"title": "Forbidden"})
            else:
                self.reply(route, 200, [{"id": REQUEST_ID, "reference": "REQ-DEMO-001", "status": self.request_status,
                    "needs": [{"id": NEED_ID}]}])
        elif request.method == "GET" and path == f"/api/v1/requests/{REQUEST_ID}":
            self.reply(route, 200, {"id": REQUEST_ID, "reference": "REQ-DEMO-001", "isMultiNeed": self.is_multi_need,
                "description": "Fictional food support", "status": self.request_status, "version": VERSION,
                "needs": [{"id": NEED_ID, "serviceName": "Fictional food parcel", "status": "Accepted", "quantity": 1}]})
        elif request.method == "GET" and path == f"/api/v1/requests/{REQUEST_ID}/progress":
            accepted = 1 if self.outcome_status == "Accepted" else 0
            self.reply(route, 200, {"id": REQUEST_ID, "reference": "REQ-DEMO-001", "status": self.request_status,
                "description": "Fictional food support", "history": [], "needs": [{
                    "needId": NEED_ID, "service": "Fictional food parcel", "standard": "Weekly parcel",
                    "requiredQuantity": 1, "status": self.need_status, "assignedQuantity": 1,
                    "acceptedQuantity": accepted, "remainingQuantity": 1 - accepted,
                    "assignments": [{"id": "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa", "reference": "REF-DEMO-001",
                        "scopeDescription": "Fictional weekly parcel", "assignedQuantity": 1,
                        "acceptedQuantity": accepted, "status": "Assigned", "outcomes": [{
                            "id": OUTCOME_ID, "reference": "OUT-DEMO-001", "reportedQuantity": 1,
                            "description": "Fictional delivery report", "status": self.outcome_status,
                            "submittedAt": "2026-11-27T10:00:00Z", "version": VERSION,
                            "evidence": [{"id": EVIDENCE_ID, "originalName": "fictional receipt.pdf",
                                "mediaType": "application/pdf", "sizeBytes": 4096, "uploadedAt": "2026-11-27T10:00:00Z"}],
                        }]}],
                }]})
        elif request.method == "GET" and path == f"/api/v1/requests/{REQUEST_ID}/needs/{NEED_ID}/history":
            self.reply(route, 200, [{"action": "Clarification", "reason": "Please explain the quantity needed."}])
        elif request.method == "POST" and path == f"/api/v1/requests/{REQUEST_ID}/needs/{NEED_ID}/clarifications":
            if self.clarification_conflict:
                self.reply(route, 409, {"title": "Request changed"})
            else:
                self.need_status = "Submitted"
                self.reply(route, 200, {"needStatus": self.need_status})
        elif request.method == "GET" and path == f"/api/v1/requests/{REQUEST_ID}/history":
            self.reply(route, 200, self.history)
        elif request.method == "POST" and path == f"/api/v1/outcomes/{OUTCOME_ID}/reviews":
            self.outcome_status = call["body"]["decision"]
            self.reply(route, 200, {"id": OUTCOME_ID, "reference": "OUT-DEMO-001", "status": self.outcome_status})
        elif request.method == "POST" and path == f"/api/v1/requests/{REQUEST_ID}/closure":
            self.request_status = "Completed"
            self.history.append({"action": "RequestClosed", "reason": None, "occurredAt": "2026-11-27T11:00:00Z"})
            route.fulfill(status=204)
        else:
            self.reply(route, 404, {"title": "Not found"})

    @staticmethod
    def reply(route, status, body):
        route.fulfill(status=status, json=body)


class RoleWorkflowBrowserTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.playwright = sync_playwright().start()
        cls.browser = cls.playwright.chromium.launch(headless=True, args=BROWSER_ARGS)
        cls.base = os.environ.get("WEB_TEST_URL", "http://localhost:8081")

    @classmethod
    def tearDownClass(cls):
        cls.browser.close()
        cls.playwright.stop()

    def page_for(self, api):
        context = self.browser.new_context()
        page = context.new_page()
        page.route("**/api/v1/**", api.handle)
        return context, page

    def test_login_uses_antiforgery_cookie_and_shows_role_links(self):
        api = BrowserApi()
        context, page = self.page_for(api)
        page.goto(self.base + "/login", wait_until="networkidle")
        page.get_by_label("Email").fill(COORDINATOR["email"])
        page.get_by_role("textbox", name="Password", exact=True).fill("FictionalPassword1!")
        page.get_by_role("button", name="Sign in").click()
        expect(page.get_by_role("heading", name="Welcome, Fictional Coordinator")).to_be_visible()
        expect(page.get_by_role("link", name="Follow-up and closure")).to_have_attribute("href", "/coordinator/follow-up")
        expect(page.get_by_role("link", name="Match and refer")).to_be_visible()
        login = next(item for item in api.calls if item["method"] == "POST" and item["path"] == "/api/v1/auth/login")
        self.assertEqual(login["headers"].get("x-csrf-token"), "fictional-csrf-token")
        self.assertIn("hh-csrf=fictional-cookie", login["headers"].get("cookie", ""))
        context.close()

    def test_beneficiary_form_validates_then_submits_through_csrf(self):
        api = BrowserApi(BENEFICIARY)
        context, page = self.page_for(api)
        page.goto(self.base + "/requests/new", wait_until="networkidle")
        expect(page.get_by_role("heading", name="Request support")).to_be_visible()
        page.get_by_role("button", name="Submit request").click()
        expect(page.get_by_role("alert")).to_contain_text("Describe the support you are asking for")
        self.assertFalse(any(item["method"] == "POST" and item["path"] == "/api/v1/requests" for item in api.calls))
        page.get_by_label("What support do you need?").fill("Fictional food support for one household.")
        page.get_by_label("Service and unit standard").select_option("99999999-9999-4999-8999-999999999999")
        page.get_by_label("I have permission to submit this request for the beneficiary.").check()
        page.get_by_label("I agree that the request details can be shared with coordinators and suitable charities.").check()
        page.get_by_role("button", name="Submit request").click()
        expect(page.get_by_role("heading", name="Request submitted")).to_be_visible()
        submitted = next(item for item in api.calls if item["method"] == "POST" and item["path"] == "/api/v1/requests")
        self.assertEqual(submitted["headers"].get("x-csrf-token"), "fictional-csrf-token")
        self.assertEqual(submitted["body"]["description"], "Fictional food support for one household.")
        self.assertTrue(submitted["body"]["authorityConfirmed"] and submitted["body"]["sharingAgreed"])
        expect(page.get_by_role("button", name="Submit request")).to_have_count(0)
        expect(page.get_by_text("REQ-DEMO-001")).to_be_visible()
        page.get_by_role("button", name="Start a new request").click()
        expect(page.get_by_label("What support do you need?")).to_have_value("")
        expect(page.get_by_label("Service and unit standard")).to_have_value("")
        expect(page.get_by_label("I have permission to submit this request for the beneficiary.")).not_to_be_checked()
        expect(page.get_by_label("I agree that the request details can be shared with coordinators and suitable charities.")).not_to_be_checked()
        page.get_by_role("button", name="Submit request").click()
        expect(page.get_by_role("alert")).to_contain_text("Describe the support you are asking for")
        self.assertEqual(sum(item["method"] == "POST" and item["path"] == "/api/v1/requests" for item in api.calls), 1)
        page.get_by_label("What support do you need?").fill("A separate fictional request.")
        page.get_by_label("Service and unit standard").select_option("99999999-9999-4999-8999-999999999999")
        page.get_by_label("I have permission to submit this request for the beneficiary.").check()
        page.get_by_label("I agree that the request details can be shared with coordinators and suitable charities.").check()
        page.get_by_role("button", name="Submit request").click()
        expect(page.get_by_role("heading", name="Request submitted")).to_be_visible()
        self.assertEqual(sum(item["method"] == "POST" and item["path"] == "/api/v1/requests" for item in api.calls), 2)
        context.close()

    def test_beneficiary_responds_to_need_clarification(self):
        api = BrowserApi(BENEFICIARY)
        api.need_status = "Clarification"
        context, page = self.page_for(api)
        page.goto(self.base + "/requests/progress", wait_until="networkidle")
        expect(page.get_by_text("Coordinator note: Please explain the quantity needed.")).to_be_visible()
        expect(page.get_by_role("button", name="Send clarification")).to_be_disabled()
        page.get_by_label("Your response").fill("Two people share this support.")
        page.get_by_role("button", name="Send clarification").click()
        expect(page.get_by_text("Your clarification was sent to the coordinator.")).to_be_visible()
        expect(page.get_by_role("button", name="Send clarification")).to_have_count(0)
        submitted = next(item for item in api.calls if item["path"].endswith("/clarifications"))
        self.assertEqual(submitted["body"], {"explanation": "Two people share this support.", "version": VERSION})
        self.assertEqual(submitted["headers"].get("x-csrf-token"), "fictional-csrf-token")
        context.close()

    def test_clarification_conflict_preserves_response(self):
        api = BrowserApi(BENEFICIARY)
        api.need_status = "Clarification"
        api.clarification_conflict = True
        context, page = self.page_for(api)
        page.goto(self.base + "/requests/progress", wait_until="networkidle")
        page.get_by_label("Your response").fill("Fictional explanation")
        page.get_by_role("button", name="Send clarification").click()
        expect(page.get_by_role("alert")).to_contain_text("This request changed")
        expect(page.get_by_label("Your response")).to_have_value("Fictional explanation")
        expect(page.get_by_text("Your clarification was sent to the coordinator.")).to_have_count(0)
        context.close()

    def test_beneficiary_request_primary_flow_at_phone_tablet_and_desktop(self):
        for width, height in ((375, 812), (768, 1024), (1280, 800)):
            with self.subTest(width=width):
                api = BrowserApi(BENEFICIARY)
                context = self.browser.new_context(viewport={"width": width, "height": height},
                                                   is_mobile=width < 600, has_touch=width < 600)
                page = context.new_page()
                page.route("**/api/v1/**", api.handle)
                page.goto(self.base + "/requests/new", wait_until="networkidle")
                expect(page.get_by_role("heading", name="Request support")).to_be_visible()
                page.get_by_label("What support do you need?").fill("Fictional food support for one household.")
                page.get_by_label("Service and unit standard").select_option("99999999-9999-4999-8999-999999999999")
                page.get_by_label("I have permission to submit this request for the beneficiary.").check()
                page.get_by_label("I agree that the request details can be shared with coordinators and suitable charities.").check()
                self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), width)
                page.get_by_role("button", name="Submit request").focus()
                page.keyboard.press("Enter")
                expect(page.get_by_role("heading", name="Request submitted")).to_be_visible()
                self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), width)
                context.close()

    def test_coordinator_reviews_evidence_and_closes_only_when_complete(self):
        api = BrowserApi(COORDINATOR)
        context = self.browser.new_context(viewport={"width": 375, "height": 812}, is_mobile=True, has_touch=True)
        page = context.new_page()
        page.route("**/api/v1/**", api.handle)
        page.on("dialog", lambda dialog: dialog.accept())
        page.goto(self.base + "/coordinator/follow-up", wait_until="networkidle")
        expect(page.get_by_role("heading", name="Follow-up and closure")).to_be_visible()
        evidence_link = page.get_by_role("link", name="fictional receipt.pdf")
        expect(evidence_link).to_be_visible()
        self.assertGreaterEqual(evidence_link.evaluate("element => element.getBoundingClientRect().height"), 44)
        self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), 375)
        expect(page.get_by_text("1 quantity remains unfulfilled")).to_be_visible()
        self.assertFalse(any(item["path"].endswith("/closure") for item in api.calls))
        page.get_by_role("button", name="Accept reported quantity").click()
        expect(page.get_by_text("Ready to close")).to_be_visible()
        page.get_by_role("button", name="Close request").click()
        expect(page.get_by_text("Already completed", exact=True)).to_be_visible()
        review = next(item for item in api.calls if item["method"] == "POST" and item["path"].endswith("/reviews"))
        close = next(item for item in api.calls if item["method"] == "POST" and item["path"].endswith("/closure"))
        self.assertEqual(review["body"]["decision"], "Accepted")
        self.assertEqual(close["body"]["version"], VERSION)
        self.assertEqual(close["headers"].get("x-csrf-token"), "fictional-csrf-token")
        self.assertTrue(any(item["action"] == "RequestClosed" for item in api.history))
        context.close()

    def test_multi_need_review_and_closure_follow_lifecycle(self):
        for status in ("InReview", "Clarification", "FullyAccepted", "PartiallyAccepted"):
            with self.subTest(status=status):
                api = BrowserApi(COORDINATOR)
                api.request_status = status
                context, page = self.page_for(api)
                page.on("dialog", lambda dialog: dialog.accept())
                page.goto(self.base + "/coordinator/follow-up", wait_until="networkidle")
                expect(page.get_by_role("button", name="Accept reported quantity")).to_be_visible()
                expect(page.get_by_role("button", name="Close request")).to_be_disabled()
                page.get_by_role("button", name="Accept reported quantity").click()
                expect(page.get_by_text("OUT-DEMO-001: accepted.")).to_be_visible()
                if status == "FullyAccepted":
                    expect(page.get_by_role("button", name="Close request")).to_be_enabled()
                    page.get_by_role("button", name="Close request").click()
                    expect(page.get_by_text("Already completed", exact=True)).to_be_visible()
                else:
                    expect(page.get_by_role("button", name="Close request")).to_be_disabled()
                context.close()

    def test_follow_up_preserves_legacy_and_terminal_guards(self):
        for status, multi in (("FullyAccepted", False), ("InReview", False), ("Completed", True), ("FullyRejected", True)):
            with self.subTest(status=status, multi=multi):
                api = BrowserApi(COORDINATOR)
                api.request_status = status
                api.is_multi_need = multi
                context, page = self.page_for(api)
                page.goto(self.base + "/coordinator/follow-up", wait_until="networkidle")
                expect(page.get_by_role("heading", name="Follow-up and closure")).to_be_visible()
                expect(page.get_by_role("button", name="Accept reported quantity")).to_have_count(0)
                if status != "Completed":
                    expect(page.get_by_role("button", name="Close request")).to_be_disabled()
                else:
                    expect(page.get_by_role("button", name="Close request")).to_have_count(0)
                self.assertFalse(any(item["method"] == "POST" and (item["path"].endswith("/reviews") or item["path"].endswith("/closure")) for item in api.calls))
                context.close()

    def test_role_specific_navigation_and_forbidden_workspace(self):
        scenarios = [
            (BENEFICIARY, "Request support", "Services and capacity"),
            (CHARITY, "Assigned referrals", "Service standards"),
            (COORDINATOR, "Follow-up and closure", "Request support"),
        ]
        for user, visible, hidden in scenarios:
            with self.subTest(role=user["roles"][0]):
                api = BrowserApi(user)
                context, page = self.page_for(api)
                page.goto(self.base + "/login", wait_until="networkidle")
                expect(page.get_by_role("heading", name=f"Welcome, {user['displayName']}")).to_be_visible()
                expect(page.get_by_role("link", name=visible)).to_be_visible()
                self.assertEqual(page.get_by_role("link", name=hidden).count(), 0)
                if user is BENEFICIARY:
                    page.goto(self.base + "/coordinator/standards", wait_until="networkidle")
                    expect(page.get_by_role("heading", name="Access not available")).to_be_visible()
                    self.assertFalse(any(item["path"] == "/api/v1/catalog/current" for item in api.calls))
                context.close()

    def test_core_workflows_reflow_without_horizontal_overflow(self):
        scenarios = [
            (BENEFICIARY, "/requests/new", "Request support"),
            (BENEFICIARY, "/requests/progress", "Your request progress"),
            (CHARITY, "/charity/application", "Your application"),
            (CHARITY, "/charity/services", "Services and capacity"),
            (CHARITY, "/charity/referrals", "Assigned referrals"),
            (COORDINATOR, "/coordinator/requests", "Assistance requests"),
            (COORDINATOR, "/coordinator/matching", "Match & refer"),
            (COORDINATOR, "/coordinator/follow-up", "Follow-up and closure"),
            (COORDINATOR, "/coordinator/standards", "Services and standards"),
            (COORDINATOR, "/coordinator/applications", "Charity applications"),
        ]
        for width, height in ((320, 740), (375, 812), (768, 1024), (1280, 800)):
            for user, path, heading in scenarios:
                with self.subTest(width=width, path=path):
                    context = self.browser.new_context(viewport={"width": width, "height": height},
                                                       is_mobile=width < 600, has_touch=width < 600)
                    page = context.new_page()
                    page.route("**/api/v1/**", BrowserApi(user).handle)
                    page.goto(self.base + path, wait_until="networkidle")
                    expect(page.get_by_role("heading", name=heading)).to_be_visible()
                    self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), width)
                    short_targets = page.locator("[aria-label='Workspace services'] a").evaluate_all(
                        "links => links.filter(link => link.getBoundingClientRect().height < 44).map(link => link.textContent)")
                    self.assertEqual(short_targets, [])
                    context.close()

    def test_api_failure_state_reflows_at_phone_tablet_and_desktop(self):
        for width, height in ((375, 812), (768, 1024), (1280, 800)):
            with self.subTest(width=width):
                api = BrowserApi(COORDINATOR)
                api.forbid_request_list = True
                context = self.browser.new_context(viewport={"width": width, "height": height},
                                                   is_mobile=width < 600, has_touch=width < 600)
                page = context.new_page()
                page.route("**/api/v1/**", api.handle)
                page.goto(self.base + "/coordinator/requests", wait_until="networkidle")
                expect(page.get_by_role("heading", name="Assistance requests")).to_be_visible()
                expect(page.get_by_role("alert")).to_contain_text("Coordinator or Administrator access is required")
                self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), width)
                context.close()

    def test_unavailable_session_and_api_forbidden_states(self):
        unavailable = BrowserApi()
        unavailable.unavailable.add("/api/v1/auth/me")
        context, page = self.page_for(unavailable)
        page.goto(self.base + "/coordinator/standards", wait_until="networkidle")
        expect(page.get_by_role("alert")).to_contain_text("session service is unavailable")
        context.close()

        denied = BrowserApi(COORDINATOR)
        denied.forbid_request_list = True
        context, page = self.page_for(denied)
        page.goto(self.base + "/coordinator/requests", wait_until="networkidle")
        expect(page.get_by_role("alert")).to_contain_text("Coordinator or Administrator access is required")
        context.close()

    def test_signup_validation_does_not_send_invalid_credentials(self):
        api = BrowserApi()
        context, page = self.page_for(api)
        page.goto(self.base + "/register/beneficiary", wait_until="networkidle")
        page.get_by_label("Your name").fill("Fictional Person")
        page.get_by_label("Email").fill("not-an-email")
        page.get_by_role("textbox", name="Password", exact=True).fill("short")
        page.get_by_role("textbox", name="Confirm password").fill("short")
        page.get_by_role("button", name="Create account").click()
        expect(page.get_by_text("Enter an email address like name@example.org.")).to_be_visible()
        expect(page.get_by_text("Use at least 12 characters.")).to_be_visible()
        self.assertFalse(any(item["method"] == "POST" and item["path"].endswith("/register/beneficiary") for item in api.calls))
        context.close()

    def test_third_party_signup_intake_safe_retry_and_requester_feedback(self):
        api = ThirdPartyRequesterApi()
        context = self.browser.new_context(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
        page = context.new_page()
        page.route("**/api/v1/**", api.handle)
        parts = urlsplit(self.base)
        requester_host = f"{parts.scheme}://requester.localhost:{parts.port or 80}"

        page.goto(requester_host + "/register/requester", wait_until="networkidle")
        page.get_by_label("Your name").fill("Fictional Intake Helper")
        page.get_by_label("Email").fill("intake-helper@example.invalid")
        page.get_by_role("textbox", name="Password", exact=True).fill("FictionalPassword123!")
        page.get_by_role("textbox", name="Confirm password").fill("FictionalPassword123!")
        page.get_by_role("button", name="Create requester account").click()
        expect(page.get_by_role("heading", name="Requester account created")).to_be_visible()
        self.assertIsNone(api.user, "Registration must remain separate from sign-in.")
        self.assertEqual(sum(call["path"] == "/api/v1/auth/register/requester" for call in api.calls), 1)
        self.assertFalse(any(call["path"] == "/api/v1/auth/login" for call in api.calls))

        page.get_by_role("link", name="Sign in to requester workspace").click()
        page.get_by_label("Email").fill("intake-helper@example.invalid")
        page.get_by_role("textbox", name="Password", exact=True).fill("FictionalPassword123!")
        page.get_by_role("button", name="Sign in").click()
        expect(page.get_by_role("link", name="Start an intake")).to_be_visible()
        page.get_by_role("link", name="Start an intake").click()
        expect(page.get_by_role("heading", name="Start a new support request")).to_be_visible()

        page.get_by_label("Name of person needing support").fill("Fictional Beneficiary")
        page.get_by_label("Contact details").fill("fictional-contact@example.invalid")
        page.get_by_label("This request is for a family or household").check()
        page.get_by_label("What support is needed?").fill("Fictional short-term food support.")
        page.get_by_label("Choose a current service").select_option("99999999-9999-4999-8999-999999999999")
        page.get_by_label("Quantity needed").fill("2")
        page.get_by_label("Describe any prior help").fill("One fictional food parcel was received last month.")
        page.get_by_label("Prior quantity (optional)").fill("1")
        page.get_by_label("Date received (optional)").fill("2026-11-30")
        page.get_by_label("Supporting evidence (optional)").set_input_files({
            "name": "fictional-prior-help.pdf", "mimeType": "application/pdf", "buffer": b"fictional pdf",
        })
        page.get_by_label("I have authority to submit this request for the person named above.").check()
        page.get_by_label("I agree the request details can be shared with coordinators and suitable approved organizations to arrange support.").check()
        page.get_by_role("button", name="Submit request").click()
        retry = page.get_by_role("button", name="Retry the same submission")
        expect(retry).to_be_visible()
        retry.click()
        expect(page.get_by_role("heading", name="Request received")).to_be_visible()
        expect(page.get_by_text("REQ-TP-0001")).to_be_visible()
        expect(page.get_by_role("status")).to_contain_text("Supporting evidence uploaded.")

        submissions = [call for call in api.intake_attempts]
        self.assertEqual(len(submissions), 2)
        self.assertEqual(submissions[0]["headers"].get("idempotency-key"), submissions[1]["headers"].get("idempotency-key"))
        self.assertEqual(submissions[0]["body"], submissions[1]["body"])
        self.assertTrue(submissions[0]["body"]["authorityConfirmed"] and submissions[0]["body"]["sharingAgreed"])
        self.assertEqual(submissions[0]["body"]["priorHelpDate"], "2026-11-30")
        self.assertEqual(sum(call["path"] == "/api/v1/requester/intakes" for call in api.calls), 2)
        self.assertTrue(any(call["path"].endswith("/prior-help-attachments") and call["method"] == "POST" for call in api.calls))

        page.get_by_role("link", name="View my requests").click()
        expect(page.locator("main h1")).to_have_text("My requests")
        expect(page.get_by_role("heading", name="Fictional approved charity", exact=True)).to_be_visible()
        expect(page.get_by_text("Completion summary")).to_be_visible()
        expect(page.get_by_text("fictional-cleared-evidence.pdf")).to_be_visible()
        page.get_by_role("button", name="Confirm this reported help").click()
        expect(page.get_by_role("status")).to_contain_text("Your response was sent")
        feedback = next(call for call in api.calls if call["path"].endswith("/feedback") and call["method"] == "POST")
        self.assertEqual(feedback["body"]["choice"], "Confirmed")
        self.assertEqual(feedback["body"]["version"], VERSION)
        self.assertEqual(feedback["headers"].get("x-csrf-token"), "fictional-csrf-token")
        self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), 390)
        context.close()

    def test_third_party_requester_responsive_layout_and_role_denial(self):
        for width, height in ((320, 740), (390, 844), (768, 1024), (1440, 900)):
            with self.subTest(width=width):
                api = ThirdPartyRequesterApi()
                api.user = {"id": REQUESTER_ID, "displayName": "Fictional Requester", "email": "requester@example.invalid", "roles": ["ThirdPartyRequester"]}
                context = self.browser.new_context(viewport={"width": width, "height": height}, is_mobile=width < 600, has_touch=width < 600)
                page = context.new_page()
                page.route("**/api/v1/**", api.handle)
                parts = urlsplit(self.base)
                page.goto(f"{parts.scheme}://requester.localhost:{parts.port or 80}/requester/intakes/new", wait_until="networkidle")
                expect(page.get_by_role("heading", name="Start a new support request")).to_be_visible()
                self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), width)
                short_targets = page.locator("[aria-label='Workspace services'] a").evaluate_all("links => links.filter(link => link.getBoundingClientRect().height < 44).map(link => link.textContent)")
                self.assertEqual(short_targets, [])
                if width == 320:
                    page.get_by_role("button", name="Change language to Arabic").click()
                    expect(page.get_by_role("heading", name="بدء طلب مساعدة جديد")).to_be_visible()
                    self.assertEqual(page.locator(".requester-app").get_attribute("dir"), "rtl")
                context.close()

        denied_api = ThirdPartyRequesterApi()
        denied_api.user = BENEFICIARY
        context = self.browser.new_context()
        page = context.new_page()
        page.route("**/api/v1/**", denied_api.handle)
        parts = urlsplit(self.base)
        page.goto(f"{parts.scheme}://requester.localhost:{parts.port or 80}/requester/intakes/new", wait_until="networkidle")
        expect(page.get_by_role("heading", name="Requester account required")).to_be_visible()
        self.assertFalse(any(call["path"] in ("/api/v1/catalog/current", "/api/v1/requester/intakes") for call in denied_api.calls))
        context.close()

    def test_third_party_requester_can_dispute_an_accepted_report(self):
        api = ThirdPartyRequesterApi()
        api.user = {"id": REQUESTER_ID, "displayName": "Fictional Requester", "email": "requester@example.invalid", "roles": ["ThirdPartyRequester"]}
        api.intakes.append({"id": "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa", "reference": "REQ-TP-0001", "status": "Completed", "createdAt": "2026-12-17T09:00:00Z", "version": VERSION})
        context = self.browser.new_context(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
        page = context.new_page()
        page.route("**/api/v1/**", api.handle)
        parts = urlsplit(self.base)
        page.goto(f"{parts.scheme}://requester.localhost:{parts.port or 80}/requester/requests", wait_until="networkidle")
        page.get_by_role("button", name="Dispute this report").click()
        page.get_by_label("Explain what is incorrect or still needed").fill("The reported quantity does not match what was received.")
        page.get_by_role("button", name="Send dispute").click()
        expect(page.get_by_role("status")).to_contain_text("Your response was sent")
        expect(page.get_by_text("A dispute is waiting for coordinator review.")).to_be_visible()
        feedback = next(call for call in api.calls if call["path"].endswith("/feedback") and call["method"] == "POST")
        self.assertEqual(feedback["body"]["choice"], "Disputed")
        self.assertEqual(feedback["body"]["version"], VERSION)
        self.assertIn("does not match", feedback["body"]["reason"])
        self.assertLessEqual(page.evaluate("document.documentElement.scrollWidth"), 390)
        context.close()

    def test_third_party_requester_validation_empty_and_unavailable_states(self):
        api = ThirdPartyRequesterApi()
        api.user = {"id": REQUESTER_ID, "displayName": "Fictional Requester", "email": "requester@example.invalid", "roles": ["ThirdPartyRequester"]}
        context = self.browser.new_context(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
        page = context.new_page()
        page.route("**/api/v1/**", api.handle)
        parts = urlsplit(self.base)
        requester_host = f"{parts.scheme}://requester.localhost:{parts.port or 80}"

        page.goto(requester_host + "/requester/intakes/new", wait_until="networkidle")
        page.get_by_label("Name of person needing support").fill("Fictional Beneficiary")
        page.get_by_label("What support is needed?").fill("Fictional current support need.")
        page.get_by_label("Choose a current service").select_option("99999999-9999-4999-8999-999999999999")
        page.get_by_role("button", name="Submit request").click()
        expect(page.get_by_text("Confirm authority and information sharing to continue.")).to_be_visible()
        self.assertFalse(any(call["path"] == "/api/v1/requester/intakes" and call["method"] == "POST" for call in api.calls))

        page.goto(requester_host + "/requester/requests", wait_until="networkidle")
        expect(page.get_by_role("heading", name="You have not submitted any requests yet.")).to_be_visible()

        api.unavailable.add("/api/v1/catalog/current")
        page.goto(requester_host + "/requester/intakes/new", wait_until="networkidle")
        expect(page.get_by_role("alert")).to_contain_text("We could not load current services")
        api.unavailable.clear()
        page.get_by_role("button", name="Refresh").click()
        expect(page.get_by_label("Choose a current service")).to_be_visible()
        context.close()

    def test_third_party_requester_feedback_conflict_requires_review_before_retry(self):
        api = ThirdPartyRequesterApi()
        api.user = {"id": REQUESTER_ID, "displayName": "Fictional Requester", "email": "requester@example.invalid", "roles": ["ThirdPartyRequester"]}
        api.intakes.append({"id": "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa", "reference": "REQ-TP-0001", "status": "Completed", "createdAt": "2026-12-17T09:00:00Z", "version": VERSION})
        api.fail_feedback_with_conflict = True
        context = self.browser.new_context(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
        page = context.new_page()
        page.route("**/api/v1/**", api.handle)
        parts = urlsplit(self.base)
        page.goto(f"{parts.scheme}://requester.localhost:{parts.port or 80}/requester/requests", wait_until="networkidle")
        page.get_by_role("button", name="Confirm this reported help").click()
        expect(page.get_by_role("alert")).to_contain_text("The request changed before your update was saved")
        self.assertEqual(api.feedback, [], "A conflicted confirmation must not be treated as saved.")
        page.get_by_role("button", name="Confirm this reported help").click()
        expect(page.get_by_role("status")).to_contain_text("Your response was sent")
        self.assertEqual(len(api.feedback), 1)
        context.close()


if __name__ == "__main__":
    unittest.main()
