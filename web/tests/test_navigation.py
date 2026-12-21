import json
import os
import unittest
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright

BROWSER_ARGS = [
    '--no-proxy-server',
    '--host-resolver-rules=MAP localhost 127.0.0.1,MAP *.localhost 127.0.0.1',
]


class NavigationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.playwright = sync_playwright().start()
        cls.browser = cls.playwright.chromium.launch(headless=True, args=BROWSER_ARGS)
        cls.base = os.environ.get('WEB_TEST_URL', 'http://localhost:8081')

    @classmethod
    def tearDownClass(cls):
        cls.browser.close()
        cls.playwright.stop()

    def test_navigation_and_browser_history(self):
        page = self.browser.new_page()
        page.goto(self.base, wait_until='networkidle')
        page.get_by_role('link', name='See how it works').click()
        expect(page.get_by_role('heading', name='How it works')).to_be_visible()
        page.reload(wait_until='networkidle')
        expect(page.get_by_text('A person makes a request')).to_be_visible()
        page.go_back(wait_until='networkidle')
        expect(page.get_by_role('heading', name='Coordinate requests for assistance.')).to_be_visible()
        page.close()

    def test_mobile_layout_and_keyboard_navigation(self):
        page = self.browser.new_page(viewport={'width': 375, 'height': 812})
        page.goto(self.base, wait_until='networkidle')
        self.assertLessEqual(page.evaluate('document.documentElement.scrollWidth'), 375)
        page.keyboard.press('Tab')
        self.assertEqual(page.evaluate('document.activeElement.getAttribute("aria-label")'), 'Helping Hands home')
        page.keyboard.press('Tab')
        page.keyboard.press('Enter')
        expect(page.get_by_role('heading', name='How it works')).to_be_visible()
        page.close()

    def test_demo_page_renders_on_mobile(self):
        page = self.browser.new_page(viewport={'width': 375, 'height': 812})
        page.goto(self.base + '/demo', wait_until='networkidle')
        expect(page.get_by_role('heading', name='Beneficiary request demo')).to_be_visible()
        self.assertLessEqual(page.evaluate('document.documentElement.scrollWidth'), 375)
        page.close()

    def _workspace_url(self, workspace, path='/'):
        parts = urlsplit(self.base)
        return f'{parts.scheme}://{workspace}.localhost:{parts.port or 80}{path}'

    def test_role_specific_host_entry_points(self):
        cases = (
            ('requester', 'Get support from approved charities', 'Choose a requester account', '/register'),
            ('charity', 'Coordinate support through your charity', 'Apply as a charity', '/register/charity'),
            ('admin', 'Coordinate assistance clearly', 'Sign in', '/login'),
        )
        for workspace, heading, action, target in cases:
            with self.subTest(workspace=workspace):
                for width, height in ((390, 844), (768, 1024), (1440, 900)):
                    page = self.browser.new_page(viewport={'width': width, 'height': height})
                    page.route('**/api/v1/auth/me', lambda route: route.fulfill(status=401, content_type='application/problem+json', body='{"status":401}'))
                    page.goto(self._workspace_url(workspace), wait_until='networkidle')
                    expect(page.get_by_role('heading', name=heading)).to_be_visible()
                    expect(page.locator('.workspace-entry-actions').get_by_role('link', name=action)).to_have_attribute('href', target)
                    self.assertLessEqual(page.evaluate('document.documentElement.scrollWidth'), width)
                    page.close()

    def test_requester_registration_offers_self_and_third_party_paths(self):
        page = self.browser.new_page()
        page.goto(self._workspace_url('requester', '/register'), wait_until='networkidle')
        expect(page.get_by_role('link', name='I need support for myself')).to_have_attribute('href', '/register/beneficiary')
        expect(page.get_by_role('link', name='I am requesting support for someone')).to_have_attribute('href', '/register/requester')
        self.assertEqual(page.get_by_role('link', name='I represent a charity').count(), 0)
        page.close()

    def test_wrong_host_path_shows_guidance_without_rendering_workflow(self):
        page = self.browser.new_page()
        page.route('**/api/v1/auth/me', lambda route: route.fulfill(status=401, content_type='application/problem+json', body='{"status":401}'))
        page.goto(self._workspace_url('requester', '/coordinator/requests'), wait_until='networkidle')
        expect(page.get_by_role('heading', name='This page belongs to another workspace')).to_be_visible()
        expect(page.get_by_role('link', name='Open Admin workspace')).to_have_attribute('href', self._workspace_url('admin', '/coordinator/requests'))
        self.assertFalse(page.get_by_role('heading', name='Assistance requests').is_visible())
        page.close()

    def test_wrong_host_session_failure_can_be_retried(self):
        page = self.browser.new_page()
        attempts = {'count': 0}

        def check_session(route):
            attempts['count'] += 1
            if attempts['count'] == 1:
                route.fulfill(status=503, content_type='application/problem+json', body='{"status":503}')
            else:
                route.fulfill(status=401, content_type='application/problem+json', body='{"status":401}')

        page.route('**/api/v1/auth/me', check_session)
        page.goto(self._workspace_url('requester', '/coordinator/requests'), wait_until='networkidle')
        expect(page.get_by_role('heading', name='Workspace cannot be checked')).to_be_visible()
        page.get_by_role('button', name='Try again').click()
        expect(page.get_by_role('heading', name='This page belongs to another workspace')).to_be_visible()
        self.assertEqual(attempts['count'], 2)
        page.close()

    def test_anonymous_host_workflow_requires_sign_in_before_loading_records(self):
        page = self.browser.new_page()
        requests = []

        def handle(route):
            path = urlsplit(route.request.url).path
            requests.append(path)
            if path == '/api/v1/auth/me':
                route.fulfill(status=401, content_type='application/problem+json', body='{"status":401}')
            else:
                route.fulfill(status=200, content_type='application/json', body='[]')

        page.route('**/api/v1/**', handle)
        page.goto(self._workspace_url('requester', '/requests/progress'), wait_until='networkidle')
        expect(page.get_by_role('heading', name='Sign in to use this workspace')).to_be_visible()
        expect(page.get_by_role('navigation', name='Public navigation').get_by_role('link', name='Sign in')).to_have_attribute('href', '/login')
        self.assertFalse(any(path.startswith('/api/v1/requests') for path in requests))
        page.close()

    def test_wrong_role_host_does_not_mount_protected_workflow(self):
        page = self.browser.new_page()
        requests = []

        def handle(route):
            path = urlsplit(route.request.url).path
            if path == '/api/v1/auth/me':
                route.fulfill(status=200, content_type='application/json', body=json.dumps({
                    'id': 'fictional-beneficiary-id', 'displayName': 'Fictional Beneficiary',
                    'email': 'beneficiary@example.test', 'roles': ['Beneficiary'],
                }))
            elif path == '/api/v1/auth/antiforgery':
                route.fulfill(status=200, content_type='application/json', body='{"requestToken":"fictional-token","headerName":"X-CSRF-TOKEN"}')
            elif path == '/api/v1/auth/logout':
                requests.append(path)
                route.fulfill(status=204)
            else:
                requests.append(path)
                route.fulfill(status=403, content_type='application/problem+json', body='{"status":403}')

        page.route('**/api/v1/**', handle)
        page.goto(self._workspace_url('admin', '/coordinator/requests'), wait_until='networkidle')
        expect(page.get_by_role('heading', name='This account cannot use this workspace')).to_be_visible()
        expect(page.get_by_role('link', name='Open Requester workspace')).to_have_attribute('href', 'http://requester.localhost:8081')
        self.assertFalse(any(path.startswith('/api/v1/requests') for path in requests))
        page.get_by_role('button', name='Sign out').click()
        expect(page.get_by_role('heading', name='Sign in to use this workspace')).to_be_visible()
        self.assertIn('/api/v1/auth/logout', requests)
        page.close()


class EmailValidationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.playwright = sync_playwright().start()
        cls.browser = cls.playwright.chromium.launch(headless=True, args=BROWSER_ARGS)
        cls.base = os.environ.get('WEB_TEST_URL', 'http://localhost:8081')

    @classmethod
    def tearDownClass(cls):
        cls.browser.close()
        cls.playwright.stop()

    def _mock_auth_api(self, page, roles=None, login_status=204):
        requests = []
        signed_in = {'value': False}
        session_roles = roles or []

        def handle(route):
            request = route.request
            path = urlsplit(request.url).path
            if path == '/api/v1/auth/antiforgery':
                route.fulfill(status=200, content_type='application/json', body=json.dumps({
                    'requestToken': 'fictional-csrf-token', 'headerName': 'X-CSRF-TOKEN',
                }))
            elif path == '/api/v1/auth/me':
                if signed_in['value']:
                    route.fulfill(status=200, content_type='application/json', body=json.dumps({
                        'id': 'fictional-account-id', 'displayName': 'Fictional User',
                        'email': 'person@example.test', 'roles': session_roles,
                    }))
                else:
                    route.fulfill(status=401, content_type='application/problem+json', body=json.dumps({
                        'title': 'Unauthorized', 'status': 401,
                    }))
            elif path in (
                '/api/v1/auth/register/beneficiary',
                '/api/v1/auth/register/charity',
                '/api/v1/auth/login',
            ):
                requests.append({'path': path, 'payload': request.post_data_json})
                if path == '/api/v1/auth/login':
                    if login_status == 204:
                        signed_in['value'] = True
                        route.fulfill(status=204, body='')
                    else:
                        route.fulfill(status=login_status, content_type='application/problem+json', body=json.dumps({
                            'title': 'Unauthorized', 'status': login_status,
                        }))
                elif path.endswith('/beneficiary'):
                    route.fulfill(status=201, content_type='application/json', body=json.dumps({
                        'accountId': 'fictional-account-id', 'beneficiaryId': 'fictional-beneficiary-id',
                        'reference': 'BEN-EMAIL-TEST',
                    }))
                else:
                    route.fulfill(status=201, content_type='application/json', body=json.dumps({
                        'accountId': 'fictional-account-id', 'recipientId': 'fictional-recipient-id',
                        'reference': 'REC-EMAIL-TEST',
                    }))
            else:
                route.continue_()

        page.route('**/api/v1/**', handle)
        return requests

    def _workspace_url(self, workspace, path='/'):
        parts = urlsplit(self.base)
        return f'{parts.scheme}://{workspace}.localhost:{parts.port or 80}{path}'

    def test_host_registration_then_sign_in_reaches_the_mapped_workspace(self):
        scenarios = (
            ('requester', '/register/beneficiary', [
                ('Your name', 'Fictional Beneficiary'), ('Email', 'beneficiary@example.test'),
                ('Password', 'FictionalPassword123!'),
            ], 'Create account', 'Your account is created', 'Beneficiary', 'Request support'),
            ('charity', '/register/charity', [
                ('Your name', 'Fictional Representative'), ('Email', 'representative@example.test'),
                ('Password', 'FictionalPassword123!'), ('Organization name', 'Fictional Charity'),
                ('Organization contact email', 'charity@example.test'),
            ], 'Submit application', 'Application received', 'RecipientRepresentative', 'Your application'),
        )
        for host, path, fields, submit_label, success_heading, role, nav_link in scenarios:
            with self.subTest(host=host):
                page = self.browser.new_page()
                requests = self._mock_auth_api(page, roles=[role])
                page.goto(self._workspace_url(host, path), wait_until='networkidle')
                for label, value in fields:
                    page.get_by_label(label, exact=True).fill(value)
                    if label == 'Password':
                        page.get_by_label('Confirm password', exact=True).fill(value)
                page.get_by_role('button', name=submit_label).click()
                expect(page.get_by_role('heading', name=success_heading)).to_be_visible()
                page.locator('.auth-slip').get_by_role('link', name='Sign in').click()
                expect(page.get_by_label('Email', exact=True)).to_be_visible()
                expect(page).to_have_url(self._workspace_url(host, '/login'))
                page.get_by_label('Email', exact=True).fill(fields[1][1])
                page.get_by_label('Password', exact=True).fill('FictionalPassword123!')
                page.get_by_role('button', name='Sign in').click()
                expect(page.get_by_role('heading', name='Welcome, Fictional User')).to_be_visible()
                expect(page.get_by_role('link', name=nav_link)).to_be_visible()
                self.assertEqual(requests[0]['path'], '/api/v1/auth/register/' + ('beneficiary' if host == 'requester' else 'charity'))
                self.assertEqual(requests[1]['path'], '/api/v1/auth/login')
                page.close()

    def test_admin_host_invalid_credentials_are_clear_and_do_not_authenticate(self):
        page = self.browser.new_page()
        self._mock_auth_api(page, roles=['Administrator'], login_status=401)
        page.goto(self._workspace_url('admin', '/login'), wait_until='networkidle')
        page.get_by_label('Email', exact=True).fill('admin@example.test')
        page.get_by_label('Password', exact=True).fill('WrongFictionalPassword123!')
        page.get_by_role('button', name='Sign in').click()
        expect(page.get_by_role('alert')).to_have_text('Email or password is incorrect.')
        expect(page.get_by_role('button', name='Sign in')).to_be_visible()
        self.assertEqual(page.url, self._workspace_url('admin', '/login'))
        page.close()

    def test_admin_host_sign_in_shows_administrator_workspace_links(self):
        page = self.browser.new_page()
        self._mock_auth_api(page, roles=['Administrator'])
        page.goto(self._workspace_url('admin', '/login'), wait_until='networkidle')
        page.get_by_label('Email', exact=True).fill('admin@example.test')
        page.get_by_label('Password', exact=True).fill('FictionalPassword123!')
        page.get_by_role('button', name='Sign in').click()
        expect(page.get_by_role('heading', name='Welcome, Fictional User')).to_be_visible()
        expect(page.get_by_role('link', name='Assistance requests')).to_be_visible()
        self.assertEqual(page.get_by_role('link', name='Request support').count(), 0)
        page.close()

    def _check_email_field(self, path, email_label, setup_values, submit_label, endpoint, payload_key, success_heading):
        page = self.browser.new_page()
        requests = self._mock_auth_api(page)
        try:
            page.goto(self.base + path, wait_until='networkidle')
            for label, value in setup_values:
                locator = page.get_by_role('textbox', name=label, exact=True) if label == 'Password' else page.get_by_label(label, exact=True)
                locator.fill(value)
                if label == 'Password' and path != '/login':
                    page.get_by_label('Confirm password', exact=True).fill(value)

            if path == '/register/beneficiary':
                contact_details = page.get_by_label('Contact details')
                self.assertEqual(contact_details.evaluate('(element) => element.tagName'), 'TEXTAREA')
            elif path == '/register/charity':
                registration_information = page.get_by_label('Registration information')
                self.assertEqual(registration_information.evaluate('(element) => element.tagName'), 'TEXTAREA')

            field = page.get_by_label(email_label, exact=True)
            expect(field).to_be_visible()
            self.assertEqual(field.get_attribute('type'), 'email')
            self.assertIsNotNone(field.get_attribute('required'))

            field.fill('')
            page.get_by_role('button', name=submit_label).click()
            expect(field).to_have_attribute('aria-invalid', 'true')
            error_id = field.get_attribute('id') + '-error'
            self.assertIn(error_id, (field.get_attribute('aria-describedby') or '').split())
            expect(page.locator(f'#{error_id}')).to_have_text('Enter your email address.')
            self.assertEqual(requests, [])

            field.fill('not-an-email')
            page.get_by_role('button', name=submit_label).click()
            expect(field).to_have_attribute('aria-invalid', 'true')
            expect(page.locator(f'#{error_id}')).to_have_text('Enter an email address like name@example.org.')
            self.assertEqual(requests, [])

            valid_email = 'fictional@example.test'
            field.fill(valid_email)
            page.get_by_role('button', name=submit_label).click()
            expect(page.get_by_role('heading', name=success_heading)).to_be_visible()
            self.assertEqual(len(requests), 1)
            self.assertEqual(requests[0]['path'], endpoint)
            self.assertEqual(requests[0]['payload'][payload_key], valid_email)
        finally:
            page.close()

    def test_beneficiary_and_charity_signup_email_fields(self):
        cases = (
            (
                '/register/beneficiary', 'Email',
                [('Your name', 'Fictional Beneficiary'), ('Password', 'FictionalPassword123!')],
                'Create account', '/api/v1/auth/register/beneficiary', 'email', 'Your account is created',
            ),
            (
                '/register/charity', 'Email',
                [('Your name', 'Fictional Representative'), ('Password', 'FictionalPassword123!'),
                 ('Organization name', 'Fictional Food Bank'), ('Organization contact email', 'contact@example.test')],
                'Submit application', '/api/v1/auth/register/charity', 'email', 'Application received',
            ),
            (
                '/register/charity', 'Organization contact email',
                [('Your name', 'Fictional Representative'), ('Password', 'FictionalPassword123!'),
                 ('Organization name', 'Fictional Food Bank'), ('Email', 'representative@example.test')],
                'Submit application', '/api/v1/auth/register/charity', 'contactDetails', 'Application received',
            ),
        )
        for case in cases:
            with self.subTest(field=case[1]):
                self._check_email_field(*case)

    def test_login_email_field(self):
        self._check_email_field(
            '/login', 'Email', [('Password', 'FictionalPassword123!')],
            'Sign in', '/api/v1/auth/login', 'email', 'Welcome, Fictional User',
        )

    def test_wrong_role_login_redirects_to_the_authorized_workspace(self):
        page = self.browser.new_page()
        requests = self._mock_auth_api(page, roles=['Coordinator'])
        page.goto(self._workspace_url('requester', '/login'), wait_until='networkidle')
        page.get_by_label('Email', exact=True).fill('coordinator@example.test')
        page.get_by_label('Password', exact=True).fill('FictionalPassword123!')
        page.get_by_role('button', name='Sign in').click()

        expect(page).to_have_url(self._workspace_url('admin', '/login?workspaceRedirect=admin'))
        expect(page.get_by_role('heading', name='Welcome, Fictional User')).to_be_visible()
        expect(page.get_by_role('link', name='Assistance requests')).to_be_visible()
        self.assertEqual([request['path'] for request in requests], ['/api/v1/auth/login'])
        self.assertEqual(page.get_by_role('link', name='Requester intake').count(), 0)
        self.assertEqual(page.get_by_role('link', name='Assistance requests').count(), 1)
        page.close()


if __name__ == '__main__':
    unittest.main()
