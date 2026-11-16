#!/usr/bin/env python3
"""
Generate Google Play Console store listing assets:
- 1024x500 Feature Graphic
- 1080x1920 Phone Screenshots (5 showcase screens)
"""

import os
from PIL import Image, ImageDraw, ImageFont

ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUTPUT_FASTLANE = os.path.join(ROOT_DIR, "android/fastlane/metadata/android/en-US/images")
OUTPUT_PLAY_STORE = os.path.join(ROOT_DIR, "assets/play_store_assets")

os.makedirs(os.path.join(OUTPUT_FASTLANE, "phoneScreenshots"), exist_ok=True)
os.makedirs(OUTPUT_PLAY_STORE, exist_ok=True)

# System Fonts
FONT_REGULAR = "/System/Library/Fonts/Supplemental/Arial.ttf"
FONT_BOLD = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"

def get_font(bold=False, size=24):
    path = FONT_BOLD if bold else FONT_REGULAR
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()

# Brand Colors
C_PRIMARY = (0, 120, 255, 255)       # #0078FF Royal Blue
C_PRIMARY_DARK = (0, 91, 214, 255)   # #005BD6
C_ACCENT = (251, 5, 0, 255)          # #FB0500 Brand Red
C_YELLOW = (255, 207, 92, 255)       # #FFCF5C Brand Yellow
C_GREEN = (0, 176, 116, 255)         # #00B074 Brand Green
C_NAVY_DARK = (10, 22, 40, 255)      # #0A1628
C_BG_DARK = (11, 17, 32, 255)        # #0B1120
C_SURFACE_DARK = (19, 34, 56, 255)   # #132238
C_CARD_DARK = (27, 45, 74, 255)      # #1B2D4A
C_BORDER_DARK = (41, 62, 96, 255)    # #293E60
C_TEXT_WHITE = (248, 250, 252, 255)  # #F8FAFC
C_TEXT_MUTED = (148, 163, 184, 255)  # #94A3B8

def draw_gradient_vertical(img, top_color, bottom_color):
    draw = ImageDraw.Draw(img)
    w, h = img.size
    for y in range(h):
        r = int(top_color[0] + (bottom_color[0] - top_color[0]) * (y / h))
        g = int(top_color[1] + (bottom_color[1] - top_color[1]) * (y / h))
        b = int(top_color[2] + (bottom_color[2] - top_color[2]) * (y / h))
        draw.line([(0, y), (w, y)], fill=(r, g, b, 255))

def rounded_rect(draw, xy, r, fill, outline=None, width=1):
    draw.rounded_rectangle(xy, radius=r, fill=fill, outline=outline, width=width)

# =========================================================================
# 1. GENERATE FEATURE GRAPHIC (1024 x 500)
# =========================================================================
def generate_feature_graphic():
    w, h = 1024, 500
    img = Image.new("RGBA", (w, h))
    draw_gradient_vertical(img, (8, 16, 32), (0, 60, 160))
    draw = ImageDraw.Draw(img)

    # Accent decorative glow circles
    draw.ellipse([(700, -100), (1150, 350)], fill=(0, 120, 255, 45))
    draw.ellipse([(850, 150), (1200, 500)], fill=(251, 5, 0, 30))

    # Load and place Logo
    logo_path = os.path.join(ROOT_DIR, "assets/images/roots_logo.png")
    if os.path.exists(logo_path):
        logo = Image.open(logo_path).convert("RGBA")
        logo = logo.resize((150, 150), Image.Resampling.LANCZOS)
        # Circular badge for logo
        rounded_rect(draw, [60, 50, 230, 220], 35, fill=(255, 255, 255, 240), outline=C_PRIMARY, width=3)
        img.paste(logo, (70, 60), logo)

    # Title & Subtitle
    f_title = get_font(bold=True, size=52)
    f_sub = get_font(bold=True, size=24)
    f_desc = get_font(bold=False, size=20)
    f_pill = get_font(bold=True, size=18)

    draw.text((260, 60), "ROOTS CLASSES", font=f_title, fill=C_TEXT_WHITE)
    draw.text((262, 130), "IIT-JEE (Main & Adv) • NEET • FOUNDATION (8th-12th)", font=f_sub, fill=C_YELLOW)
    draw.text((262, 175), "Empowering aspirants with structured live batches & test series", font=f_desc, fill=C_TEXT_MUTED)

    # 4 Highlights Pills
    pills = [
        ("★ 50,000+ Enrolled Students", C_PRIMARY_DARK),
        ("✓ Live & Recorded Classes", (15, 118, 110, 255)),
        ("⚡ All India Test Series (AIR)", (180, 83, 9, 255)),
        ("💬 1-on-1 Faculty Mentorship", (159, 18, 57, 255)),
    ]

    rx = 60
    ry = 260
    for text, bg_col in pills:
        bbox = draw.textbbox((0, 0), text, font=f_pill)
        pw = bbox[2] - bbox[0] + 40
        ph = 50
        rounded_rect(draw, [rx, ry, rx + pw, ry + ph], 25, fill=bg_col, outline=(255, 255, 255, 120), width=1)
        draw.text((rx + 20, ry + 12), text, font=f_pill, fill=C_TEXT_WHITE)
        rx += pw + 20
        if rx > 900:
            rx = 60
            ry += 70

    # Bottom Banner Stripe
    rounded_rect(draw, [60, 420, 964, 470], 15, fill=(15, 26, 46, 220), outline=C_BORDER_DARK, width=1)
    f_bottom = get_font(bold=True, size=18)
    draw.text((80, 432), "🌐 Official Website: https://rootsclasses.in", font=f_bottom, fill=C_TEXT_WHITE)
    draw.text((680, 432), "🎓 Best Coaching in Class", font=f_bottom, fill=C_YELLOW)

    # Save
    p1 = os.path.join(OUTPUT_FASTLANE, "featureGraphic.png")
    p2 = os.path.join(OUTPUT_PLAY_STORE, "feature_graphic_1024x500.png")
    img.convert("RGB").save(p1, "PNG")
    img.convert("RGB").save(p2, "PNG")
    print(f"✓ Saved Feature Graphic: {p1}")

# =========================================================================
# 2. SCREENSHOT BUILDER HELPER
# =========================================================================
def draw_phone_frame(draw, img, screen_w, screen_h):
    """Draws a premium smartphone mockup frame centered in bottom half."""
    phone_w = 840
    phone_h = 1380
    px = (screen_w - phone_w) // 2
    py = 460
    radius = 54

    # Phone outer shadow & frame
    rounded_rect(draw, [px - 8, py - 8, px + phone_w + 8, py + phone_h + 8], radius + 8, fill=(40, 50, 70, 255))
    rounded_rect(draw, [px, py, px + phone_w, py + phone_h], radius, fill=C_BG_DARK, outline=(70, 85, 115, 255), width=3)

    # Dynamic Island / Camera Notch
    cam_w = 160
    cam_h = 32
    cx = px + (phone_w - cam_w) // 2
    cy = py + 16
    rounded_rect(draw, [cx, cy, cx + cam_w, cy + cam_h], 16, fill=(0, 0, 0, 255))

    # Inner Screen Rect (px+12, py+12 to px+phone_w-12, py+phone_h-12)
    sx = px + 14
    sy = py + 14
    sw = phone_w - 28
    sh = phone_h - 28

    # Status Bar
    f_status = get_font(bold=True, size=20)
    draw.text((sx + 36, sy + 18), "09:41", font=f_status, fill=C_TEXT_WHITE)
    draw.text((sx + sw - 120, sy + 18), "5G  85% 🔋", font=f_status, fill=C_TEXT_WHITE)

    # Top In-App Bar
    app_bar_y = sy + 56
    rounded_rect(draw, [sx + 10, app_bar_y, sx + sw - 10, app_bar_y + 70], 18, fill=C_SURFACE_DARK, outline=C_BORDER_DARK)
    f_bar_title = get_font(bold=True, size=24)
    draw.text((sx + 35, app_bar_y + 20), "Roots Classes", font=f_bar_title, fill=C_PRIMARY)
    draw.text((sx + sw - 110, app_bar_y + 20), "🔔   👤", font=f_bar_title, fill=C_TEXT_WHITE)

    # Bottom Navigation Bar
    nav_y = sy + sh - 80
    rounded_rect(draw, [sx + 10, nav_y, sx + sw - 10, sy + sh - 10], 18, fill=C_SURFACE_DARK, outline=C_BORDER_DARK)
    f_nav = get_font(bold=True, size=18)
    tabs = ["🏠 Home", "📚 Classes", "📝 Tests", "💡 Doubts", "👤 Profile"]
    tab_step = (sw - 20) // len(tabs)
    for i, t in enumerate(tabs):
        tx = sx + 20 + i * tab_step
        color = C_PRIMARY if i == 0 else C_TEXT_MUTED
        draw.text((tx, nav_y + 24), t, font=f_nav, fill=color)

    return (sx, app_bar_y + 85, sw, sh - 170)

def create_screenshot_canvas(tag, title, subtitle):
    w, h = 1080, 1920
    img = Image.new("RGBA", (w, h))
    draw_gradient_vertical(img, (6, 12, 24), (10, 24, 52))
    draw = ImageDraw.Draw(img)

    # Background ambient lighting
    draw.ellipse([(w - 400, -100), (w + 200, 500)], fill=(0, 120, 255, 40))
    draw.ellipse([(-200, 200), (400, 800)], fill=(251, 5, 0, 25))

    # Top Tag
    f_tag = get_font(bold=True, size=22)
    bbox = draw.textbbox((0, 0), tag, font=f_tag)
    tw = bbox[2] - bbox[0] + 36
    th = 44
    tag_x = (w - tw) // 2
    rounded_rect(draw, [tag_x, 90, tag_x + tw, 90 + th], 22, fill=(0, 120, 255, 60), outline=C_PRIMARY, width=2)
    draw.text((tag_x + 18, 98), tag, font=f_tag, fill=C_PRIMARY)

    # Title & Subtitle
    f_title = get_font(bold=True, size=54)
    f_sub = get_font(bold=False, size=26)

    tb = draw.textbbox((0, 0), title, font=f_title)
    draw.text(((w - (tb[2] - tb[0])) // 2, 160), title, font=f_title, fill=C_TEXT_WHITE)

    sb = draw.textbbox((0, 0), subtitle, font=f_sub)
    draw.text(((w - (sb[2] - sb[0])) // 2, 235), subtitle, font=f_sub, fill=C_TEXT_MUTED)

    # Phone Frame & Screen Area
    screen_bounds = draw_phone_frame(draw, img, w, h)
    return img, draw, screen_bounds

# =========================================================================
# 3. FIVE DISTINCT SCREENSHOTS
# =========================================================================

def generate_screenshot_1():
    img, draw, (sx, sy, sw, sh) = create_screenshot_canvas(
        "LIVE & RECORDED CLASSES",
        "Learn from India's Top Educators",
        "Targeted batches for IIT-JEE, NEET & Foundation 8-12"
    )
    # Banner Card
    by = sy + 15
    rounded_rect(draw, [sx + 20, by, sx + sw - 20, by + 190], 22, fill=(0, 100, 230, 255))
    f_b1 = get_font(bold=True, size=28)
    f_b2 = get_font(bold=False, size=20)
    draw.text((sx + 45, by + 25), "Admissions Open 2026-27", font=f_b1, fill=C_YELLOW)
    draw.text((sx + 45, by + 65), "Lakshya JEE & NEET Repeaters Batch", font=f_b1, fill=C_TEXT_WHITE)
    draw.text((sx + 45, by + 105), "Apply for up to 100% Academic Scholarship", font=f_b2, fill=(230, 240, 255, 255))
    # CTA button on banner
    rounded_rect(draw, [sx + 45, by + 140, sx + 220, by + 180], 12, fill=C_ACCENT)
    draw.text((sx + 65, by + 148), "Enroll Now →", font=get_font(bold=True, size=18), fill=C_TEXT_WHITE)

    # Categories Row
    cy = by + 215
    f_cat = get_font(bold=True, size=18)
    cats = ["All Batches", "IIT-JEE", "NEET", "Class 11", "Class 12"]
    cx = sx + 20
    for i, c in enumerate(cats):
        bg = C_PRIMARY if i == 0 else C_SURFACE_DARK
        tx_col = C_TEXT_WHITE if i == 0 else C_TEXT_MUTED
        rounded_rect(draw, [cx, cy, cx + 130, cy + 46], 15, fill=bg, outline=C_BORDER_DARK)
        draw.text((cx + 18, cy + 12), c, font=f_cat, fill=tx_col)
        cx += 145

    # Course Card 1
    cy1 = cy + 70
    rounded_rect(draw, [sx + 20, cy1, sx + sw - 20, cy1 + 270], 20, fill=C_CARD_DARK, outline=C_BORDER_DARK)
    rounded_rect(draw, [sx + 40, cy1 + 20, sx + 160, cy1 + 55], 10, fill=(0, 176, 116, 40), outline=C_GREEN)
    draw.text((sx + 50, cy1 + 26), "JEE 2027", font=get_font(bold=True, size=16), fill=C_GREEN)

    draw.text((sx + 40, cy1 + 70), "Lakshya 2-Year Comprehensive JEE", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)
    draw.text((sx + 40, cy1 + 105), "Physics, Chemistry & Maths with Expert Faculty", font=get_font(bold=False, size=19), fill=C_TEXT_MUTED)
    draw.text((sx + 40, cy1 + 145), "★ 4.9 (1.2k Reviews) • 280+ Live Lectures • 90 DPPs", font=get_font(bold=True, size=18), fill=C_YELLOW)

    draw.line([(sx + 40, cy1 + 190), (sx + sw - 40, cy1 + 190)], fill=C_BORDER_DARK, width=1)
    draw.text((sx + 40, cy1 + 215), "₹ 18,999", font=get_font(bold=True, size=30), fill=C_TEXT_WHITE)
    draw.text((sx + 180, cy1 + 225), "₹ 32,000", font=get_font(bold=False, size=20), fill=C_TEXT_MUTED)
    rounded_rect(draw, [sx + sw - 180, cy1 + 205, sx + sw - 40, cy1 + 255], 14, fill=C_PRIMARY)
    draw.text((sx + sw - 160, cy1 + 218), "View Details", font=get_font(bold=True, size=18), fill=C_TEXT_WHITE)

    # Course Card 2
    cy2 = cy1 + 295
    rounded_rect(draw, [sx + 20, cy2, sx + sw - 20, cy2 + 270], 20, fill=C_CARD_DARK, outline=C_BORDER_DARK)
    rounded_rect(draw, [sx + 40, cy2 + 20, sx + 160, cy2 + 55], 10, fill=(251, 5, 0, 40), outline=C_ACCENT)
    draw.text((sx + 50, cy2 + 26), "NEET 2026", font=get_font(bold=True, size=16), fill=C_ACCENT)

    draw.text((sx + 40, cy2 + 70), "Arjuna NEET 1-Year Droppers Batch", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)
    draw.text((sx + 40, cy2 + 105), "Biology, Physics & Chemistry with NCERT Line-by-Line", font=get_font(bold=False, size=19), fill=C_TEXT_MUTED)
    draw.text((sx + 40, cy2 + 145), "★ 4.95 (2.4k Reviews) • 320+ Lectures • Daily Tests", font=get_font(bold=True, size=18), fill=C_YELLOW)

    draw.line([(sx + 40, cy2 + 190), (sx + sw - 40, cy2 + 190)], fill=C_BORDER_DARK, width=1)
    draw.text((sx + 40, cy2 + 215), "₹ 14,499", font=get_font(bold=True, size=30), fill=C_TEXT_WHITE)
    rounded_rect(draw, [sx + sw - 180, cy2 + 205, sx + sw - 40, cy2 + 255], 14, fill=C_PRIMARY)
    draw.text((sx + sw - 160, cy2 + 218), "View Details", font=get_font(bold=True, size=18), fill=C_TEXT_WHITE)

    return img

def generate_screenshot_2():
    img, draw, (sx, sy, sw, sh) = create_screenshot_canvas(
        "ALL INDIA TEST SERIES (AITS)",
        "Real-Time Exam Simulation & AIR",
        "Detailed scorecards, speed analysis and step-by-step solutions"
    )
    # Test Paper Header Card
    ty = sy + 15
    rounded_rect(draw, [sx + 20, ty, sx + sw - 20, ty + 150], 22, fill=C_CARD_DARK, outline=C_BORDER_DARK)
    draw.text((sx + 40, ty + 25), "AITS Mock Test 08 - Full Syllabus", font=get_font(bold=True, size=26), fill=C_TEXT_WHITE)
    draw.text((sx + 40, ty + 65), "JEE Advanced Pattern • 3 Hours • 75 Questions", font=get_font(bold=False, size=20), fill=C_TEXT_MUTED)
    rounded_rect(draw, [sx + 40, ty + 100, sx + 220, ty + 135], 10, fill=(0, 176, 116, 40), outline=C_GREEN)
    draw.text((sx + 50, ty + 106), "Status: Evaluated ✓", font=get_font(bold=True, size=16), fill=C_GREEN)

    # Score Highlight Hero Box
    sy1 = ty + 175
    rounded_rect(draw, [sx + 20, sy1, sx + sw - 20, sy1 + 340], 24, fill=(15, 30, 58, 255), outline=C_PRIMARY, width=2)

    # Left: Score Circle
    cx, cy = sx + 180, sy1 + 140
    r = 95
    draw.ellipse([(cx - r, cy - r), (cx + r, cy + r)], fill=C_SURFACE_DARK, outline=C_PRIMARY, width=8)
    draw.text((cx - 65, cy - 35), "248", font=get_font(bold=True, size=52), fill=C_TEXT_WHITE)
    draw.text((cx - 45, cy + 20), "/ 300 Marks", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)

    # Right: AIR & Percentile
    rx = sx + 350
    draw.text((rx, sy1 + 45), "All India Rank (AIR)", font=get_font(bold=False, size=20), fill=C_TEXT_MUTED)
    draw.text((rx, sy1 + 75), "AIR 142", font=get_font(bold=True, size=46), fill=C_YELLOW)

    draw.text((rx, sy1 + 145), "National Percentile", font=get_font(bold=False, size=20), fill=C_TEXT_MUTED)
    draw.text((rx, sy1 + 175), "99.42 %ile", font=get_font(bold=True, size=40), fill=C_GREEN)

    # Accuracy / Speed Strip inside hero
    draw.line([(sx + 40, sy1 + 250), (sx + sw - 40, sy1 + 250)], fill=C_BORDER_DARK, width=1)
    draw.text((sx + 60, sy1 + 275), "Accuracy: 94.2%", font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)
    draw.text((sx + 340, sy1 + 275), "Speed: 1.2 min/Q", font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)
    draw.text((sx + 600, sy1 + 275), "Attempt: 68/75", font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)

    # Subject-wise Breakdown Cards
    sub_y = sy1 + 365
    draw.text((sx + 30, sub_y), "Subject Performance Breakdown", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)

    subjects = [
        ("Physics", "84 / 100", "22 Correct • 1 Wrong", C_PRIMARY),
        ("Chemistry", "88 / 100", "23 Correct • 1 Wrong", C_GREEN),
        ("Mathematics", "76 / 100", "19 Correct • 2 Wrong", C_YELLOW),
    ]

    card_y = sub_y + 40
    for name, score, detail, color in subjects:
        rounded_rect(draw, [sx + 20, card_y, sx + sw - 20, card_y + 90], 16, fill=C_CARD_DARK, outline=C_BORDER_DARK)
        draw.text((sx + 45, card_y + 18), name, font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)
        draw.text((sx + 45, card_y + 52), detail, font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)
        draw.text((sx + sw - 180, card_y + 26), score, font=get_font(bold=True, size=26), fill=color)
        card_y += 105

    # Bottom CTA: Solutions
    rounded_rect(draw, [sx + 20, card_y + 10, sx + sw - 20, card_y + 75], 16, fill=C_PRIMARY)
    draw.text((sx + sw // 2 - 140, card_y + 30), "View Solutions & Explanations →", font=get_font(bold=True, size=20), fill=C_TEXT_WHITE)

    return img

def generate_screenshot_3():
    img, draw, (sx, sy, sw, sh) = create_screenshot_canvas(
        "STUDY MATERIALS & NOTES",
        "Structured Chapter Notes & DPPs",
        "Formulas, high-yield summaries and video lecture explanations"
    )
    # Search Box
    search_y = sy + 15
    rounded_rect(draw, [sx + 20, search_y, sx + sw - 20, search_y + 65], 16, fill=C_SURFACE_DARK, outline=C_BORDER_DARK)
    draw.text((sx + 45, search_y + 18), "🔍  Search formula sheets, notes, video lectures...", font=get_font(bold=False, size=20), fill=C_TEXT_MUTED)

    # Subject Folder Pills
    sub_y = search_y + 90
    subs = [("Physics", C_PRIMARY), ("Chemistry", C_GREEN), ("Maths", C_YELLOW), ("Biology", C_ACCENT)]
    fx = sx + 20
    for s_name, col in subs:
        rounded_rect(draw, [fx, sub_y, fx + 180, sub_y + 70], 16, fill=C_CARD_DARK, outline=col, width=2)
        draw.text((fx + 25, sub_y + 20), f"📁 {s_name}", font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)
        fx += 195

    # Section 1: Top Rated Revision Notes
    sec1_y = sub_y + 95
    draw.text((sx + 25, sec1_y), "Featured Revision Material (PDF)", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)

    notes = [
        ("Rotational Dynamics: Complete Formula Sheet", "Physics • Class 11 • 14 Pages PDF", "12.4k Downloads"),
        ("Chemical Kinetics & Thermodynamics Summary", "Chemistry • Class 12 • 18 Pages PDF", "9.8k Downloads"),
        ("Calculus: Definite Integration Shortcut Tricks", "Mathematics • Class 12 • 22 Pages PDF", "15.1k Downloads"),
    ]

    ny = sec1_y + 40
    for title, meta, dls in notes:
        rounded_rect(draw, [sx + 20, ny, sx + sw - 20, ny + 115], 18, fill=C_CARD_DARK, outline=C_BORDER_DARK)
        draw.text((sx + 40, ny + 20), "📄 " + title, font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)
        draw.text((sx + 40, ny + 58), meta, font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)
        draw.text((sx + sw - 180, ny + 58), "📥 " + dls, font=get_font(bold=True, size=16), fill=C_YELLOW)
        ny += 130

    # Section 2: Video Lecture Player Preview
    sec2_y = ny + 20
    draw.text((sx + 25, sec2_y), "Recommended Video Lecture", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)

    vy = sec2_y + 40
    rounded_rect(draw, [sx + 20, vy, sx + sw - 20, vy + 240], 20, fill=(10, 20, 38, 255), outline=C_PRIMARY, width=2)
    # Video preview placeholder
    rounded_rect(draw, [sx + 40, vy + 20, sx + sw - 40, vy + 150], 14, fill=(0, 0, 0, 255))
    draw.text((sx + sw // 2 - 30, vy + 65), "▶", font=get_font(bold=True, size=48), fill=C_PRIMARY)
    draw.text((sx + sw // 2 - 60, vy + 115), "1080p HD", font=get_font(bold=True, size=16), fill=C_TEXT_WHITE)

    draw.text((sx + 40, vy + 165), "Electrostatics - Gauss Law Applications & Derivations", font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)
    draw.text((sx + 40, vy + 200), "By Er. Sharma (HOD Physics) • 45 Mins • Live Recorded", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)

    return img

def generate_screenshot_4():
    img, draw, (sx, sy, sw, sh) = create_screenshot_canvas(
        "STUDENT HUB & ACADEMICS",
        "Track Academics, Attendance & ID",
        "Verified student profile, batch timetables and fee receipts"
    )
    # Student ID Card Preview
    idy = sy + 15
    rounded_rect(draw, [sx + 20, idy, sx + sw - 20, idy + 280], 24, fill=(12, 28, 56, 255), outline=C_PRIMARY, width=2)

    # Avatar circle
    draw.ellipse([(sx + 50, idy + 35), (sx + 150, idy + 135)], fill=C_SURFACE_DARK, outline=C_PRIMARY, width=3)
    draw.text((sx + 75, idy + 55), "👨‍🎓", font=get_font(bold=True, size=46), fill=C_TEXT_WHITE)

    draw.text((sx + 175, idy + 35), "Rahul Sharma", font=get_font(bold=True, size=32), fill=C_TEXT_WHITE)
    draw.text((sx + 175, idy + 80), "Roll No: RC-2026-1042  •  Class 12th", font=get_font(bold=False, size=20), fill=C_TEXT_MUTED)
    draw.text((sx + 175, idy + 115), "Enrolled: Lakshya JEE Super-30 Batch", font=get_font(bold=True, size=19), fill=C_YELLOW)

    draw.line([(sx + 40, idy + 170), (sx + sw - 40, idy + 170)], fill=C_BORDER_DARK, width=1)

    # Mini Stats Row
    draw.text((sx + 60, idy + 195), "Attendance", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)
    draw.text((sx + 60, idy + 225), "96.4 %", font=get_font(bold=True, size=28), fill=C_GREEN)

    draw.text((sx + 320, idy + 195), "Tests Given", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)
    draw.text((sx + 320, idy + 225), "24 Mocks", font=get_font(bold=True, size=28), fill=C_PRIMARY)

    draw.text((sx + 580, idy + 195), "Fee Status", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)
    draw.text((sx + 580, idy + 225), "Paid ✓", font=get_font(bold=True, size=28), fill=C_GREEN)

    # Quick Action Tiles (4-grid)
    gy = idy + 310
    draw.text((sx + 25, gy), "Quick Academic Tools", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)

    tiles = [
        ("📅 Class Timetable", "View daily live lecture schedule"),
        ("💳 Fee Receipts", "Download tax invoices & receipts"),
        ("🏢 Offline Center", "Roots Coaching Center, Noida"),
        ("📊 Report Cards", "Term performance & test marks"),
    ]

    ty = gy + 40
    for i, (title, desc) in enumerate(tiles):
        col = i % 2
        row = i // 2
        tx = sx + 20 + col * (sw // 2)
        cur_y = ty + row * 135
        rounded_rect(draw, [tx, cur_y, tx + (sw // 2) - 20, cur_y + 115], 18, fill=C_CARD_DARK, outline=C_BORDER_DARK)
        draw.text((tx + 20, cur_y + 20), title, font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)
        draw.text((tx + 20, cur_y + 60), desc, font=get_font(bold=False, size=15), fill=C_TEXT_MUTED)

    # Recent Transaction History
    ry = ty + 295
    draw.text((sx + 25, ry), "Recent Fee Payment Receipt", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)
    rounded_rect(draw, [sx + 20, ry + 40, sx + sw - 20, ry + 160], 18, fill=C_CARD_DARK, outline=C_BORDER_DARK)
    draw.text((sx + 40, ry + 60), "Invoice #RC-2026-INV-042", font=get_font(bold=True, size=22), fill=C_TEXT_WHITE)
    draw.text((sx + 40, ry + 95), "Paid via Razorpay Live (UPI) • 05 Nov 2026", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)
    draw.text((sx + sw - 180, ry + 75), "₹ 15,000", font=get_font(bold=True, size=28), fill=C_GREEN)

    return img

def generate_screenshot_5():
    img, draw, (sx, sy, sw, sh) = create_screenshot_canvas(
        "24x7 DOUBT RESOLUTION",
        "Clear Every Doubt with Top Faculty",
        "Upload questions, receive verified solutions and 1-on-1 counseling"
    )
    # Ask Doubt Input Box
    dy = sy + 15
    rounded_rect(draw, [sx + 20, dy, sx + sw - 20, dy + 210], 22, fill=C_CARD_DARK, outline=C_BORDER_DARK)
    draw.text((sx + 40, dy + 25), "Have a Question or Problem?", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)
    rounded_rect(draw, [sx + 40, dy + 65, sx + sw - 40, dy + 135], 14, fill=C_SURFACE_DARK, outline=C_BORDER_DARK)
    draw.text((sx + 55, dy + 85), "Type your doubt or snap a photo of question...", font=get_font(bold=False, size=20), fill=C_TEXT_MUTED)

    # Action buttons inside input box
    rounded_rect(draw, [sx + 40, dy + 150, sx + 220, dy + 195], 12, fill=C_SURFACE_DARK, outline=C_BORDER_DARK)
    draw.text((sx + 55, dy + 160), "📷 Attach Photo", font=get_font(bold=True, size=17), fill=C_TEXT_WHITE)

    rounded_rect(draw, [sx + sw - 200, dy + 150, sx + sw - 40, dy + 195], 12, fill=C_PRIMARY)
    draw.text((sx + sw - 175, dy + 160), "Submit Doubt →", font=get_font(bold=True, size=17), fill=C_TEXT_WHITE)

    # Resolved Doubt Thread Example
    ty = dy + 235
    draw.text((sx + 25, ty), "Resolved Doubt Discussion", font=get_font(bold=True, size=24), fill=C_TEXT_WHITE)

    # Student question card
    rounded_rect(draw, [sx + 20, ty + 40, sx + sw - 20, ty + 165], 18, fill=(18, 30, 50, 255), outline=C_PRIMARY)
    draw.text((sx + 40, ty + 55), "👤 Asked by Rahul (Physics - Electrostatics):", font=get_font(bold=True, size=20), fill=C_PRIMARY)
    draw.text((sx + 40, ty + 90), "Why is the electric field inside a charged conductor zero in electrostatic equilibrium?", font=get_font(bold=False, size=19), fill=C_TEXT_WHITE)

    # Faculty answer card
    rounded_rect(draw, [sx + 20, ty + 185, sx + sw - 20, ty + 380], 18, fill=C_CARD_DARK, outline=C_GREEN)
    rounded_rect(draw, [sx + 40, ty + 205, sx + 250, ty + 240], 10, fill=(0, 176, 116, 40), outline=C_GREEN)
    draw.text((sx + 55, ty + 212), "✓ Verified Faculty Answer", font=get_font(bold=True, size=16), fill=C_GREEN)

    draw.text((sx + 40, ty + 255), "By Dr. Verma (Senior Physics Faculty):", font=get_font(bold=True, size=20), fill=C_TEXT_WHITE)
    draw.text((sx + 40, ty + 290), "Free electrons redistribute instantly until internal field cancels external field.", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)
    draw.text((sx + 40, ty + 325), "By Gauss's law, with net flux = 0 inside Gaussian surface, net E = 0.", font=get_font(bold=False, size=18), fill=C_TEXT_MUTED)

    # 1-on-1 Counseling Banner
    cy = ty + 405
    rounded_rect(draw, [sx + 20, cy, sx + sw - 20, cy + 140], 20, fill=(40, 18, 50, 255), outline=C_ACCENT)
    draw.text((sx + 40, cy + 25), "Need Personalized Strategy & Mentorship?", font=get_font(bold=True, size=24), fill=C_YELLOW)
    draw.text((sx + 40, cy + 60), "Schedule a 1-on-1 Counseling session with Academic Directors", font=get_font(bold=False, size=18), fill=C_TEXT_WHITE)
    rounded_rect(draw, [sx + 40, cy + 90, sx + 260, cy + 128], 10, fill=C_ACCENT)
    draw.text((sx + 60, cy + 98), "Book Counseling Slot →", font=get_font(bold=True, size=16), fill=C_TEXT_WHITE)

    return img

def main():
    print("==> Generating Google Play Store Assets for Roots Classes...")
    generate_feature_graphic()

    generators = [
        ("1_home.png", generate_screenshot_1),
        ("2_test_series.png", generate_screenshot_2),
        ("3_study_materials.png", generate_screenshot_3),
        ("4_student_profile.png", generate_screenshot_4),
        ("5_doubts_mentorship.png", generate_screenshot_5),
    ]

    for filename, fn in generators:
        img = fn()
        p1 = os.path.join(OUTPUT_FASTLANE, "phoneScreenshots", filename)
        p2 = os.path.join(OUTPUT_PLAY_STORE, filename)
        img.convert("RGB").save(p1, "PNG")
        img.convert("RGB").save(p2, "PNG")
        print(f"✓ Saved Screenshot: {p1}")

    print("\n==> All store graphics generated successfully!")

if __name__ == "__main__":
    main()
