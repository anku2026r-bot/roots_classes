#!/usr/bin/env python3
"""A throwaway stand-in for the Roots Classes backend, for UI work only.

    python3 tool/dev_stub_server.py        # serves on http://localhost:5050

WHAT THIS IS
    A development tool. It is NOT part of the app, nothing here is compiled
    into a build, and no data in this file ever reaches a student. It exists
    so the Flutter app can be driven end to end while the real backend is
    being built - every screen reachable, every parser exercised against
    realistic payloads.

WHY IT IS ALSO USEFUL TO THE BACKEND DEVELOPER
    Each handler below is the exact response shape the app already parses.
    Nine of these routes do not exist on the real backend yet:

        GET  /banners                 GET  /team            GET  /videos
        GET  /classes                 GET  /classes/{id}    GET  /test-series
        GET  /tests/{id}/questions    POST /tests/{id}/submit
        POST /payment/validate-coupon

    Until /tests/{id}/questions exists, no student can sit a paper at all.
    Until /payment/validate-coupon exists, every coupon is (correctly) refused.

    Two more are referenced by the app but still need building:
        POST /student/change-password
        a real rank/percentile in POST /result/submit_test

LOGIN
    Any email and any password are accepted here, because this is a stub with
    no user store. The real backend must not do that - the app's own
    protections against it were removed from the client in commit ebfebfa.
"""

import json
import re
from datetime import datetime, timedelta, timezone
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = 5050
NOW = datetime.now(timezone.utc)


def iso(dt):
    return dt.isoformat()


# --------------------------------------------------------------------------
# Fixtures. Deliberately partial in places, so the app's "hide what we were
# not told" behaviour gets exercised: course 3 has no educator and no rating,
# faculty 2 has no qualification, video 2 has no view count.
# --------------------------------------------------------------------------

EDUCATOR = {
    "id": "edu_01",
    "name": "Akash Gupta",
    "subject": "Physics",
    "experience": "12 Years",
    "qualification": "M.Sc. Physics",
}

COURSES = [
    {
        "_id": "course_jee_2026",
        "title": "JEE Main & Advanced 2026",
        "subtitle": "Two-year classroom programme",
        "description": "Full syllabus for Physics, Chemistry and Mathematics, "
                       "with weekly tests and doubt sessions.",
        "category": "Engineering (JEE)",
        "educator": EDUCATOR,
        "validity": "Valid till May 2026",
        "price": 24000,
        "discountPrice": 18000,
        "rating": 4.6,
        "totalStudents": 212,
        "liveClassesCount": 180,
        "recordedLecturesCount": 240,
        "studyMaterialsCount": 64,
        "testSeriesCount": 18,
        "lectures": [
            {"id": "lec_1", "title": "Units and Measurement", "durationMinutes": 72,
             "isCompleted": True},
            {"id": "lec_2", "title": "Kinematics in One Dimension", "durationMinutes": 85,
             "isLive": True},
            {"id": "lec_3", "title": "Laws of Motion", "durationMinutes": 90},
        ],
        "materials": [
            {"id": "mat_1", "title": "Mechanics Formula Sheet", "fileType": "PDF",
             "fileSize": "1.2 MB", "downloadUrl": "https://example.invalid/mechanics.pdf"},
            {"id": "mat_2", "title": "Rotational Motion DPP", "fileType": "PDF"},
        ],
    },
    {
        "_id": "course_neet_2026",
        "title": "NEET UG 2026 Medical",
        "subtitle": "Biology, Physics and Chemistry",
        "description": "NCERT line-by-line coverage with weekly biology practicals.",
        "category": "Medical (NEET)",
        "educator": {"id": "edu_02", "name": "Shweta Kashyap", "subject": "Biology",
                     "experience": "9 Years", "qualification": "M.Sc. Botany"},
        "validity": "Valid till May 2026",
        "price": 22000,
        "discountPrice": 16500,
        "rating": 4.4,
        "totalStudents": 168,
        "liveClassesCount": 165,
        "recordedLecturesCount": 210,
    },
    {
        # Deliberately sparse: no educator, no rating, no counts. The app must
        # show the title and price and hide everything it was not told.
        "_id": "course_foundation_10",
        "title": "Foundation Class 10",
        "description": "Board preparation with Olympiad-level practice.",
        "category": "Foundation (8-10)",
        "price": 9000,
    },
]

TEST_SERIES = [
    {
        "id": "ts_jee_full",
        "_id": "ts_jee_full",
        "title": "JEE Main Full Syllabus Series",
        "description": "Ten full-length papers to the latest NTA pattern.",
        "category": "Engineering (JEE)",
        "numberOfTests": 2,
        "totalQuestions": 150,
        "totalMarks": 600,
        "durationMinutes": 180,
        "price": 1499,
        "isPaid": True,
        "attemptsCount": 84,
        "tests": [
            {"id": "test_jee_1", "testSeriesId": "ts_jee_full",
             "title": "Full Mock Test 1", "durationMinutes": 180,
             "totalQuestions": 3, "totalMarks": 12, "isFree": True},
            {"id": "test_jee_2", "testSeriesId": "ts_jee_full",
             "title": "Full Mock Test 2", "durationMinutes": 180,
             "totalQuestions": 3, "totalMarks": 12},
        ],
    },
    {
        # Sparse on purpose, and with no papers in it yet.
        "id": "ts_neet_ch",
        "_id": "ts_neet_ch",
        "title": "NEET Chapterwise",
        "category": "Medical (NEET)",
        "price": 0,
        "isPaid": False,
    },
]

QUESTIONS = [
    {
        "_id": "q1", "questionNumber": 1, "section": "Physics",
        "questionText": "A body moves with uniform acceleration. Which graph of "
                        "velocity against time describes it?",
        "options": [{"text": "A straight line through the origin"},
                    {"text": "A horizontal straight line"},
                    {"text": "A parabola"},
                    {"text": "A hyperbola"}],
        "correctOptionIndex": 0, "marksPositive": 4, "marksNegative": 1,
        "explanation": "Uniform acceleration means velocity changes at a constant "
                       "rate, so v against t is a straight line.",
    },
    {
        "_id": "q2", "questionNumber": 2, "section": "Chemistry",
        "questionText": "Which of these has the largest first ionisation enthalpy?",
        "options": [{"text": "Sodium"}, {"text": "Magnesium"},
                    {"text": "Aluminium"}, {"text": "Silicon"}],
        "correctOptionIndex": 3, "marksPositive": 4, "marksNegative": 1,
        "explanation": "Ionisation enthalpy rises across a period.",
    },
    {
        # No correctOptionIndex on purpose. The app must mark this "Not scored"
        # rather than treating option A as the answer.
        "_id": "q3", "questionNumber": 3, "section": "Mathematics",
        "questionText": "What is the derivative of sin(x) with respect to x?",
        "options": [{"text": "cos(x)"}, {"text": "-cos(x)"},
                    {"text": "sin(x)"}, {"text": "-sin(x)"}],
        "marksPositive": 4, "marksNegative": 1,
    },
]

BANNERS = [
    {"id": "b1", "title": "Admissions open for the 2026 batch",
     "subtitle": "Classroom and online seats at the Ludhiana centre",
     "tag": "ADMISSIONS OPEN", "ctaText": "See batches"},
    {"id": "b2", "title": "Free scholarship test every Sunday",
     "subtitle": "Sit the RSAT and find your starting level",
     "tag": "RSAT", "ctaText": "Book a slot"},
]

TEAM = [
    {"id": "t1", "name": "Akash Gupta", "designation": "Head of Physics",
     "subject": "Physics", "experience": "12 Years",
     "qualification": "M.Sc. Physics", "bio": "Teaches mechanics and electromagnetism.",
     "expertiseTags": ["Mechanics", "Electromagnetism"]},
    # No qualification, no rating: the app must hide those lines.
    {"id": "t2", "name": "Shweta Kashyap", "designation": "Biology Faculty",
     "subject": "Biology", "experience": "9 Years"},
]

VIDEOS = [
    {"id": "v1", "title": "How to read NCERT Biology line by line",
     "subject": "Biology", "instructorName": "Shweta Kashyap",
     "duration": "14:20", "durationSeconds": 860, "views": 312,
     "category": "All", "description": "A worked example of NCERT annotation.",
     "topicsCovered": ["Annotation method", "Revision cycles"]},
    # No views, no duration: both must be hidden.
    {"id": "v2", "title": "Rotational motion: the three mistakes",
     "subject": "Physics", "instructorName": "Akash Gupta", "category": "All",
     "description": "Common errors in torque problems."},
]

STUDENT = {
    "_id": "stu_1001",
    "fullName": "Test Student",
    "email": "student@rootsclasses.com",
    "phone": "9876500000",
    "currentClass": "12th Standard",
    "interestedCourse": "Engineering (JEE)",
    "gender": "Male",
    "address": "Civil Lines, Ludhiana",
    "dateofBirth": "2008-03-14",
    "isEmailVerified": True,
    "role": "student",
    "createdAt": iso(NOW - timedelta(days=200)),
}


def route(path, method, body):
    """Return the JSON body for a path, or None for 404."""
    p = path.split("?")[0].rstrip("/") or "/"

    # ---- auth -----------------------------------------------------------
    if p == "/student/login":
        return {"success": True, "token": "stub-session-token",
                "user": STUDENT, "message": "Login successful"}
    if p == "/student/register":
        return {"success": True, "token": "stub-session-token", "user": STUDENT}
    if p == "/student/get-student":
        return {"success": True, "user": STUDENT}
    if p in ("/student/send-otp", "/student/verify-otp",
             "/student/reset-password", "/student/change-password"):
        return {"success": True, "message": "Done."}

    # ---- courses --------------------------------------------------------
    if p == "/course/get-approved-course" or p == "/classes":
        return {"courses": COURSES}
    if p == "/course/get-course-by-id":
        wanted = (body or {}).get("courseId")
        for c in COURSES:
            if c["_id"] == wanted:
                return {"course": c}
        return {"course": COURSES[0]}
    m = re.fullmatch(r"/classes/([^/]+)", p)
    if m:
        for c in COURSES:
            if c["_id"] == m.group(1):
                return {"data": c}
        return None

    # ---- tests ----------------------------------------------------------
    if p in ("/test/get_isPublish", "/test-series"):
        return {"tests": TEST_SERIES}
    m = re.fullmatch(r"/test-series/([^/]+)", p)
    if m:
        for t in TEST_SERIES:
            if t["id"] == m.group(1):
                return {"data": t}
        return None
    if re.fullmatch(r"/tests/[^/]+/questions", p):
        return {"data": QUESTIONS}
    if p == "/result/start-test":
        return {"success": True, "data": {"sessionId": "sess_1"}}
    if p == "/result/submit_test" or re.fullmatch(r"/tests/[^/]+/submit", p):
        # A real backend computes rank across every submission. Returning it
        # here is what lets the scorecard show a rank at all - the app shows
        # none when the server sends none.
        return {"data": {
            "attemptId": "att_stub_1",
            "testId": (body or {}).get("testId", "test_jee_1"),
            "testTitle": "Full Mock Test 1",
            "totalQuestions": 3, "attemptedCount": 2,
            "correctCount": 1, "incorrectCount": 1, "unattemptedCount": 1,
            "totalScore": 3, "maxMarks": 12,
            "accuracyPercentage": 50.0,
            "timeTakenSeconds": (body or {}).get("timeTakenSeconds", 600),
            "percentile": 72.4, "rank": 23, "totalParticipants": 84,
            "submittedAt": iso(NOW),
            "questionsAnalysis": [],
        }}

    # ---- home -----------------------------------------------------------
    if p == "/banners":
        return {"data": BANNERS}
    if p == "/team":
        return {"data": TEAM}
    if p == "/videos":
        return {"data": VIDEOS}

    # ---- payments -------------------------------------------------------
    if p == "/payment/get-my-course":
        return {"courses": [{"_id": "course_jee_2026", "title": "JEE Main & Advanced 2026",
                             "courseId": "course_jee_2026",
                             "pricePaid": 18000,
                             "enrolledAt": iso(NOW - timedelta(days=36)),
                             "expiresAt": iso(NOW + timedelta(days=300))}]}
    if p == "/payment/get-purchased-tests":
        return {"tests": [{"_id": "ts_jee_full", "testSeriesId": "ts_jee_full",
                           "title": "JEE Main Full Syllabus Series"}]}
    if p == "/payment/validate-coupon":
        return {"valid": False, "message": "This coupon is not valid."}
    if p == "/payment/create-payment":
        amount = int((body or {}).get("amount") or 0)
        return {"success": True, "keyId": "rzp_test_stub",
                "enrollmentId": "enr_stub_1", "finalPrice": amount / 100,
                "order": {"id": "order_stub_1", "amount": amount, "currency": "INR"}}
    if p == "/payment/verify-payment":
        return {"success": True, "message": "Payment verified."}

    # ---- admin ----------------------------------------------------------
    if p == "/admin/getall_student":
        return {"data": [STUDENT]}
    if p == "/admin/admin-login":
        return {"success": True, "token": "stub-admin-token"}

    return None


class Handler(BaseHTTPRequestHandler):
    def _respond(self, payload, status=200):
        raw = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def _handle(self, method):
        body = None
        length = int(self.headers.get("Content-Length") or 0)
        if length:
            try:
                body = json.loads(self.rfile.read(length) or b"{}")
            except ValueError:
                body = {}
        payload = route(self.path, method, body)
        if payload is None:
            self._respond({"success": False, "message": "Not found in stub"}, 404)
        else:
            self._respond(payload)

    def do_GET(self):
        self._handle("GET")

    def do_POST(self):
        self._handle("POST")

    def log_message(self, fmt, *args):
        print(f"  {self.command:4} {self.path.split('?')[0]}")


if __name__ == "__main__":
    print(f"Roots Classes dev stub on http://localhost:{PORT}  (Ctrl-C to stop)")
    HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
