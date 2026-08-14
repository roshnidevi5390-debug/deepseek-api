# Nobita_PATCHED_V18 - ULTRA EDITION (FULLY FIXED)
"""
╔══════════════════════════════════════════════════════════════╗
║           SMS BLAST BOT  v3.1 — ULTRA EDITION               ║
║  🔥 FIXED: Every device 1 SMS per round                    ║
║  ✅ FIXED: Pure Round Robin - Super Fast                   ║
║  ✅ NEW: Custom Time Redeem Codes                          ║
║  ✅ NEW: Unlimited Uses + Custom Credits                   ║
║  👑 Owner: @BlurNobita                                      ║
╚══════════════════════════════════════════════════════════════╝
"""

import asyncio, json, os, time, logging, random, string
from datetime import datetime, timedelta
import aiohttp
from aiogram import Bot, Dispatcher, F, Router
from aiogram.types import (
    Message, CallbackQuery,
    InlineKeyboardMarkup, InlineKeyboardButton,
    FSInputFile,
    BufferedInputFile,
    MessageEntity
)
from aiogram.filters import Command, CommandStart
from aiogram.fsm.context import FSMContext
from aiogram.fsm.state import State, StatesGroup
from aiogram.fsm.storage.memory import MemoryStorage
from aiogram.exceptions import TelegramBadRequest
from aiogram.enums import ButtonStyle, ParseMode

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s — %(message)s",
    datefmt="%H:%M:%S"
)
log = logging.getLogger("BlastBot")

# ========== CONFIG ==========
MAIN_OWNER = 7651030474
SUPER_ADMIN_NAME = "@BlurNobita"
SUPER_ADMIN_LINK = "tg://user?id=7651030474"
SUPER_ADMINS = [7651030474]

BOT_TOKEN = "8986715357:AAFKKodNQ-8O7ESgKLP4990tqQ3ncB4T_KI"
_DATA_FILE = "blast_data.json"
_VERSION = "v3.1-ULTRA"
_PROGRESS_UPDATE_INTERVAL = 1.0
_BACKGROUND_SCAN_INTERVAL = 60.0

# SUPER FAST SPEED
SPEED_FAST = 0.01
SPEED_MEDIUM = 0.03
SPEED_SLOW = 0.05
SPEED_DEFAULT = SPEED_FAST

# ========== PREMIUM EMOJI IDs ==========
E = {
    "crown": "6129705083501293112",
    "crown2": "6129553312241949602",
    "crown3": "6129778965528713511",
    "star": "6129909635613726974",
    "stars": "6235403472741603087",
    "star2": "6129915811776698328",
    "sparkle": "6129479035077531636",
    "glow": "6129405805885135490",
    "diamond": "6129509499280563691",
    "gem": "6129410405795110009",
    "fire": "6129792056589031358",
    "fire2": "6129897266107915247",
    "bolt": "6129805465476929485",
    "lightning": "6129695952400820630",
    "fast": "6129639980387015660",
    "heart": "6147617184479711380",
    "heartfire": "6129932613688764241",
    "blue_heart": "6129736771769997767",
    "sparkling_heart": "6136406830210882173",
    "money": "5197434882321567830",
    "money2": "6291555900939310414",
    "dollar": "5197434882321567830",
    "card": "6129926111108275647",
    "gift": "6269240200057065969",
    "gift2": "6129727043669072880",
    "stats": "5190806721286657692",
    "shield": "6086672466132865380",
    "check": "6129812419028982717",
    "verified": "6147565374289220368",
    "tick": "6129828611055689014",
    "cross": "6120526072669803034",
    "block": "6129840374971112593",
    "stop": "6129780378572954907",
    "send": "5188487846968732572",
    "back": "6129517792862413944",
    "home": "6129464049714639025",
    "refresh": "6120532167382928460",
    "users": "6129553312241949602",
    "user": "6129553312241949602",
    "firebase": "6129792056589031358",
    "target": "6129913342170506824",
    "info": "6291988271002031790",
    "warning": "6129782440157256336",
    "list": "6129926111108275647",
    "broadcast": "6129433877791382400",
    "settings": "6129553312241949602",
    "add": "6129553312241949602",
    "remove": "6129486856212979482",
    "edit": "6129553312241949602",
    "manage": "6129553312241949602",
    "speed": "6129805465476929485",
    "slow": "6129553312241949602",
    "protect": "6129906126625447892",
    "track": "6129553312241949602",
    "history": "6269118781331609137",
    "export": "6129780378572954907",
    "import": "6129553312241949602",
    "plan": "6291673342525052729",
    "redeem": "6131660826924292492",
    "refer": "6291579536144340765",
    "help": "6129553312241949602",
    "sms": "6129579597441801084",
    "join": "6129553312241949602",
    "link": "6129589862413638401",
    "sleep": "6129553312241949602",
}

# ========== BUTTON BUILDERS ==========

def premium_btn(text: str, callback: str, emoji_key: str = None, style: str = "secondary") -> InlineKeyboardButton:
    style_map = {"primary": ButtonStyle.PRIMARY, "success": ButtonStyle.SUCCESS, "danger": ButtonStyle.DANGER, "secondary": None}
    return InlineKeyboardButton(
        text=text,
        callback_data=callback,
        icon_custom_emoji_id=E.get(emoji_key) if emoji_key else None,
        style=style_map.get(style)
    )

def normal_btn(text: str, callback: str) -> InlineKeyboardButton:
    return InlineKeyboardButton(
        text=text,
        callback_data=callback,
        icon_custom_emoji_id=None,
        style=None
    )

def url_btn(text: str, url: str) -> InlineKeyboardButton:
    return InlineKeyboardButton(
        text=text,
        url=url,
        icon_custom_emoji_id=None,
        style=None
    )

def make_kb(rows: list) -> InlineKeyboardMarkup:
    return InlineKeyboardMarkup(inline_keyboard=rows)

# ========== PER-USER SESSIONS ==========
class UserSession:
    __slots__ = ['uid', 'cancelled', 'sent', 'failed', 'task', 'start_time', 'lock', 'number']
    def __init__(self, uid: int):
        self.uid = uid
        self.cancelled = False
        self.sent = 0
        self.failed = 0
        self.task = None
        self.start_time = time.time()
        self.lock = asyncio.Lock()
        self.number = None

USER_SESSIONS = {}
SESSIONS_LOCK = asyncio.Lock()
CACHED_DEVICES = []
LAST_SCAN_TIME = 0
SCANNING_IN_PROGRESS = False
SCAN_STATUS = "Not started"
FB_DEVICE_COUNTS = {}
SCAN_LOCK = asyncio.Lock()
PROTECTED_NUMBERS = {}

# ========== STATES ==========
class S(StatesGroup):
    send_number = State()
    send_message = State()
    send_speed = State()
    send_count = State()
    owner_send_number = State()
    owner_send_message = State()
    owner_send_speed = State()
    owner_send_count = State()
    admin_send_number = State()
    admin_send_message = State()
    admin_send_speed = State()
    admin_send_count = State()
    redeem_code = State()
    add_firebase = State()
    add_firebase_batch = State()
    add_owner = State()
    add_admin = State()
    ban_user = State()
    unban_user = State()
    broadcast = State()
    fj_add_channel = State()
    fj_add_link = State()
    add_plan_name = State()
    add_plan_price = State()
    add_plan_credits = State()
    add_plan_link = State()
    add_credits_uid = State()
    add_credits_amount = State()
    deduct_credits_uid = State()
    deduct_credits_amount = State()
    gen_redeem_credits = State()
    gen_redeem_uses = State()
    gen_redeem_time = State()
    set_ref_credits = State()
    protect_number = State()
    track_number = State()
    transfer_credits_uid = State()
    transfer_credits_amount = State()
    add_all_credits_amount = State()
    deduct_all_credits_amount = State()
    toggle_transfer = State()
    set_multiplier = State()
    premium_approve_uid = State()
    remove_premium_uid = State()

# ========== DATA FUNCTIONS ==========
def _default_data() -> dict:
    return {
        "owners": [MAIN_OWNER],
        "admins": [],
        "banned": [],
        "free_mode": False,
        "approved": [],
        "firebases": [],
        "users": {},
        "stats": {"total_sent": 0, "total_failed": 0, "api_usage": {}},
        "premium": {"ref_credits": 3},
        "force_join": {"enabled": False, "channels": []},
        "pricing": {"plans": []},
        "redeem_codes": {},
        "settings": {
            "ref_credits": 3,
            "max_owners": 6,
            "transfer_enabled": True,
            "multiplier": 3
        },
        "sms_history": {},
        "activity_log": [],
        "protected_numbers": {},
        "fb_selected": []
    }

def load() -> dict:
    if os.path.exists(_DATA_FILE):
        try:
            with open(_DATA_FILE, "r", encoding="utf-8") as f:
                data = json.load(f)
            default = _default_data()
            for k, v in default.items():
                if k not in data:
                    data[k] = v
            if MAIN_OWNER not in data.get("owners", []):
                data["owners"].insert(0, MAIN_OWNER)
            if "transfer_enabled" not in data.get("settings", {}):
                data.setdefault("settings", {})["transfer_enabled"] = True
            if "multiplier" not in data.get("settings", {}):
                data.setdefault("settings", {})["multiplier"] = 3
            return data
        except Exception as e:
            log.error(f"Load error: {e}")
    d = _default_data()
    save(d)
    return d

def save(d: dict):
    with open(_DATA_FILE, "w", encoding="utf-8") as f:
        json.dump(d, f, indent=2, ensure_ascii=False)

def reg_user(uid: int, name: str, d: dict):
    k = str(uid)
    if k not in d["users"]:
        d["users"][k] = {
            "name": name, "uses": 0, "credits": 0,
            "joined_at": int(time.time()),
            "refer_code": None, "referred_by": None,
            "sms_history": [],
            "premium": False
        }

def is_main_owner(uid: int) -> bool:
    return uid == MAIN_OWNER

def is_owner(uid: int, d: dict) -> bool:
    return uid in d.get("owners", [MAIN_OWNER]) or uid in SUPER_ADMINS

def is_admin(uid: int, d: dict) -> bool:
    return is_owner(uid, d) or uid in d.get("admins", [])

def is_banned(uid: int, d: dict) -> bool:
    return uid in d.get("banned", [])

def is_premium(uid: int, d: dict) -> bool:
    return uid in d.get("approved", [])

def can_use(uid: int, d: dict) -> bool:
    if is_banned(uid, d):
        return False
    if is_admin(uid, d):
        return True
    if d.get("free_mode"):
        return True
    if is_premium(uid, d):
        return True
    return False

def get_user_credits(uid: int, d: dict) -> int:
    return d.get("users", {}).get(str(uid), {}).get("credits", 0)

def add_credits(uid: int, amount: int, d: dict):
    k = str(uid)
    if k not in d.get("users", {}):
        d["users"][k] = {"credits": 0}
    d["users"][k]["credits"] = d["users"][k].get("credits", 0) + amount

def deduct_credits(uid: int, amount: int, d: dict) -> bool:
    k = str(uid)
    if k in d.get("users", {}):
        current = d["users"][k].get("credits", 0)
        if current >= amount:
            d["users"][k]["credits"] = current - amount
            return True
    return False

def generate_user_refer_code(uid: int, d: dict) -> str:
    k = str(uid)
    if k in d.get("users", {}) and d["users"][k].get("refer_code"):
        return d["users"][k]["refer_code"]
    while True:
        code = "REF" + "".join(random.choices(string.ascii_uppercase + string.digits, k=8))
        exists = any(u.get("refer_code") == code for u in d.get("users", {}).values())
        if not exists:
            break
    if k in d.get("users", {}):
        d["users"][k]["refer_code"] = code
    return code

def process_referral(new_uid: int, code: str, d: dict) -> tuple:
    referrer_uid = None
    for uid_str, udata in d.get("users", {}).items():
        if udata.get("refer_code") == code:
            referrer_uid = int(uid_str)
            break
    if not referrer_uid:
        return False, "Invalid referral code!", None
    if referrer_uid == new_uid:
        return False, "Apna code khud use nahi kar sakte!", None
    if d["users"].get(str(new_uid), {}).get("referred_by"):
        return False, "Aap pehle se refer ho chuke hain!", None
    ref_credits = d.get("settings", {}).get("ref_credits", 3)
    add_credits(new_uid, ref_credits, d)
    add_credits(referrer_uid, ref_credits, d)
    d["users"][str(new_uid)]["referred_by"] = referrer_uid
    save(d)
    return True, f"Welcome! Aapko {ref_credits} credits mile hain!", referrer_uid

def fmt_time(ts: int) -> str:
    return datetime.fromtimestamp(ts).strftime("%d/%m/%Y %H:%M")

def fmt_duration(seconds: int) -> str:
    if seconds < 60:
        return f"{seconds}s"
    return f"{seconds // 60}m {seconds % 60}s"

def mask_number(number: str) -> str:
    if len(number) <= 4:
        return number
    return number[:2] + "******" + number[-4:]

def get_scan_status() -> str:
    global SCAN_STATUS, CACHED_DEVICES, LAST_SCAN_TIME, SCANNING_IN_PROGRESS
    if SCANNING_IN_PROGRESS:
        return "Scanning..."
    if not CACHED_DEVICES:
        return "No devices"
    device_count = len(CACHED_DEVICES)
    time_diff = time.time() - LAST_SCAN_TIME
    if time_diff < 60:
        return f"{device_count} devices"
    elif time_diff < 300:
        return f"{device_count} devices ({int(time_diff/60)}m old)"
    else:
        return f"{device_count} devices ({int(time_diff/60)}m old)"

def log_activity(d: dict, action: str, uid: int, details: str = ""):
    d.setdefault("activity_log", []).append({
        "timestamp": int(time.time()), "uid": uid, "action": action, "details": details
    })
    if len(d["activity_log"]) > 1000:
        d["activity_log"] = d["activity_log"][-1000:]

def progress_bar(current: int, total: int, width: int = 20) -> str:
    if total <= 0:
        return "░" * width
    filled = min(width, int(width * current / total))
    return "█" * filled + "░" * (width - filled)

def progress_text(sent: int, failed: int, total: int, credits: int = None, speed_label: str = "FAST") -> str:
    total_sent = sent + failed
    bar = progress_bar(total_sent, total)
    percent = int((total_sent / total) * 100) if total > 0 else 0
    
    lines = [
        f"⏳ Sending SMS...\n",
        f"{bar} {percent}%\n",
        f"✅ Sent: {sent}",
        f"❌ Failed: {failed}",
        f"📊 Progress: {total_sent} / {total}",
        f"⚡ Speed: {speed_label}\n",
    ]
    if credits is not None:
        lines.append(f"💳 Credits Left: {credits}")
    lines.append(f"\n🛑 Stop button dabayein agar beech mein rokna ho.")
    return "\n".join(lines)

# ========== FORCE JOIN FUNCTIONS ==========
async def check_membership(bot: Bot, uid: int, channel_id: str) -> bool:
    try:
        member = await bot.get_chat_member(int(channel_id), uid)
        return member.status in ("member", "administrator", "creator")
    except Exception:
        return False

async def user_joined_all(bot: Bot, uid: int, d: dict) -> tuple[bool, list]:
    fj = d.get("force_join", {})
    if not fj.get("enabled", False):
        return True, []
    channels = fj.get("channels", [])
    missing = []
    for ch in channels:
        if ch.get("required", True):
            if not await check_membership(bot, uid, ch["id"]):
                missing.append(ch)
    return len(missing) == 0, missing

def force_join_text(missing: list) -> str:
    lines = [
        "⛔ Bot Use Karne Ke Liye Pehle Join Karein!\n\n",
        "👇 Niche diye gaye channels/groups join karein:\n"
    ]
    for ch in missing:
        lines.append(f"• <a href='{ch['link']}'>{ch.get('title', 'Channel')}</a>")
    lines.append("\n\nJoin karne ke baad /start karein ya Refresh dabayein.")
    return "\n".join(lines)

def force_join_kb(missing: list) -> InlineKeyboardMarkup:
    rows = []
    row = []
    count = 0
    
    for ch in missing:
        btn = url_btn(
            text="Join Channel",
            url=ch["link"]
        )
        row.append(btn)
        count += 1
        
        if count == 3:
            rows.append(row)
            row = []
            count = 0
    
    if row:
        rows.append(row)
    
    rows.append([
        normal_btn(
            text="Joined! Check Now",
            callback="fj:check"
        )
    ])
    
    return make_kb(rows)

# ========== KEYBOARD BUILDERS ==========

def owner_kb(d: dict) -> InlineKeyboardMarkup:
    mode_text = "Disable Free Mode" if d.get("free_mode") else "Enable Free Mode"
    mode_cb = "owner:free:off" if d.get("free_mode") else "owner:free:on"
    
    transfer_enabled = d.get("settings", {}).get("transfer_enabled", True)
    transfer_text = "Disable Transfer" if transfer_enabled else "Enable Transfer"
    transfer_cb = "owner:toggle_transfer:off" if transfer_enabled else "owner:toggle_transfer:on"
    
    multiplier = d.get("settings", {}).get("multiplier", 3)
    
    rows = [
        [
            normal_btn("Send SMS", "owner:send"),
            normal_btn("Manage Firebase", "owner:fb:menu")
        ],
        [
            normal_btn("Super Admins", "owner:owners:menu"),
            normal_btn("Admins", "owner:admins:menu")
        ],
        [
            normal_btn("View Users", "owner:users:list"),
            normal_btn("Ban User", "owner:ban")
        ],
        [
            normal_btn("Unban User", "owner:unban:menu"),
            normal_btn("Broadcast", "owner:broadcast")
        ],
        [
            normal_btn("API Stats", "owner:stats"),
            normal_btn("Activity Log", "owner:activity")
        ],
        [
            normal_btn("Pricing Plans", "owner:pricing:menu"),
            normal_btn("Redeem Codes", "owner:redeem:menu")
        ],
        [
            normal_btn("Add Credits", "owner:credits:add"),
            normal_btn("Deduct Credits", "owner:credits:deduct")
        ],
        [
            normal_btn("Add Credits All", "owner:add_all_credits"),
            normal_btn("Deduct Credits All", "owner:deduct_all_credits")
        ],
        [
            normal_btn("Premium Users", "owner:premium:menu"),
            normal_btn("Force Join", "owner:fj:menu")
        ],
        [
            normal_btn("Settings", "owner:settings"),
            normal_btn("SMS History", "owner:sms_history")
        ],
        [
            normal_btn("Export Script", "owner:export_script"),
            normal_btn("Protect Number", "owner:protect")
        ],
        [
            normal_btn("Protected List", "owner:protected_list"),
            normal_btn("Track Number", "owner:track")
        ],
        [
            normal_btn(transfer_text, transfer_cb)
        ],
        [
            normal_btn(f"Set Multiplier ({multiplier}x)", "owner:set_multiplier")
        ],
        [
            normal_btn(mode_text, mode_cb)
        ],
        [
            normal_btn("Refresh", "owner:refresh")
        ],
    ]
    return make_kb(rows)

def admin_kb(d: dict) -> InlineKeyboardMarkup:
    rows = [
        [
            normal_btn("Send SMS", "admin:send")
        ],
        [
            normal_btn("View Users", "admin:users:list"),
            normal_btn("API Stats", "admin:stats")
        ],
        [
            normal_btn("Ban User", "admin:ban"),
            normal_btn("Unban User", "admin:unban:menu")
        ],
        [
            normal_btn("Broadcast", "admin:broadcast"),
            normal_btn("Premium Users", "admin:premium:menu")
        ],
        [
            normal_btn("Refresh", "admin:refresh")
        ],
    ]
    return make_kb(rows)

def fb_menu_kb(d: dict, page: int = 0) -> tuple:
    fbs = d.get("firebases", [])
    per_page = 8
    total_pages = max(1, (len(fbs) + per_page - 1) // per_page)
    page = max(0, min(page, total_pages - 1))
    
    start = page * per_page
    end = min(start + per_page, len(fbs))
    current_fbs = fbs[start:end]
    
    rows = [
        [normal_btn("➕ Add Firebase", "owner:fb:add")],
        [normal_btn("📦 Add Multiple (Batch)", "owner:fb:batch_add")],
        [normal_btn("📊 Check Devices Status", "owner:fb:device_check")],
    ]
    
    selected = d.get("fb_selected", [])
    
    for fb in current_fbs:
        label = fb.get("label", fb["url"][:20])
        device_info = FB_DEVICE_COUNTS.get(fb["id"], {})
        online = device_info.get("online", 0)
        total = device_info.get("total", 0)
        is_selected = fb["id"] in selected
        checkbox = "✅" if is_selected else "⬜"
        status_icon = "🟢" if online > 0 else "🔴"
        display_text = f"{checkbox} {status_icon} {label[:18]} [{online}/{total}]"
        rows.append([
            normal_btn(display_text, f"owner:fb:select:{fb['id']}")
        ])
    
    nav_row = []
    if page > 0:
        nav_row.append(normal_btn("⬅️ Prev", f"owner:fb:page:{page-1}"))
    if page < total_pages - 1:
        nav_row.append(normal_btn("Next ➡️", f"owner:fb:page:{page+1}"))
    if nav_row:
        rows.append(nav_row)
    
    action_row = [
        normal_btn("🗑 Remove Selected", "owner:fb:remove_selected"),
        normal_btn("❌ Clear All", "owner:fb:remove_all")
    ]
    rows.append(action_row)
    rows.append([normal_btn("◀ Back", "owner:home")])
    
    selected_count = len(selected)
    status_text = f"🔥 Firebase Manager\n\n"
    status_text += f"Total: {len(fbs)} | Page {page+1}/{total_pages}\n"
    status_text += f"Selected: {selected_count}\n\n"
    
    if current_fbs:
        for fb in current_fbs:
            label = fb.get("label", fb["url"][:20])
            device_info = FB_DEVICE_COUNTS.get(fb["id"], {})
            online = device_info.get("online", 0)
            total = device_info.get("total", 0)
            is_selected = fb["id"] in selected
            checkbox = "✅" if is_selected else "⬜"
            status_icon = "🟢" if online > 0 else "🔴"
            status_text += f"{checkbox} {status_icon} {label[:20]}\n"
            status_text += f"   📱 {online} Online | {total} Total\n\n"
    else:
        status_text += "No firebases added yet."
    
    return status_text, make_kb(rows)

def owners_menu_kb(d: dict) -> InlineKeyboardMarkup:
    owners = d.get("owners", [])
    rows = []
    if len(owners) < 6:
        rows.append([normal_btn("Add Super Admin", "owner:owners:add")])
    for oid in owners:
        if oid == MAIN_OWNER:
            rows.append([normal_btn(f"{oid} (Main)", "noop")])
        else:
            rows.append([
                normal_btn(f"{oid}", "noop"),
                normal_btn("Remove", f"owner:owners:del:{oid}")
            ])
    rows.append([normal_btn("Back", "owner:home")])
    return make_kb(rows)

def admins_menu_kb(d: dict) -> InlineKeyboardMarkup:
    admins = d.get("admins", [])
    rows = [[normal_btn("Add Admin", "owner:admins:add")]]
    for aid in admins:
        rows.append([
            normal_btn(f"{aid}", "noop"),
            normal_btn("Remove", f"owner:admins:del:{aid}")
        ])
    rows.append([normal_btn("Back", "owner:home")])
    return make_kb(rows)

def premium_menu_kb(d: dict, prefix: str) -> InlineKeyboardMarkup:
    approved = d.get("approved", [])
    rows = []
    
    if prefix == "owner":
        rows.append([normal_btn("➕ Add Premium User", "owner:premium:add")])
    
    for uid in approved:
        user_data = d.get("users", {}).get(str(uid), {})
        name = user_data.get("name", "Unknown")
        rows.append([
            normal_btn(f"👑 {name[:20]} ({uid})", "noop"),
            normal_btn("Remove", f"{prefix}:premium:remove:{uid}")
        ])
    
    if not rows and prefix == "owner":
        rows.append([normal_btn("No Premium Users", "noop")])
    
    rows.append([normal_btn("◀ Back", f"{prefix}:home")])
    return make_kb(rows)

def unban_menu_kb(d: dict, prefix: str) -> InlineKeyboardMarkup:
    banned = d.get("banned", [])
    rows = []
    for bid in banned:
        rows.append([normal_btn(f"{bid}", f"{prefix}:unban:do:{bid}")])
    rows.append([normal_btn("Back", f"{prefix}:home")])
    return make_kb(rows)

def users_list_kb(d: dict, prefix: str, page: int = 0) -> tuple:
    users = d.get("users", {})
    items = list(users.items())
    per = 10
    start = page * per
    chunk = items[start:start + per]
    approved = d.get("approved", [])
    banned = d.get("banned", [])

    lines = [f"Users ({len(items)} total)\n"]
    for uid_str, udata in chunk:
        uid = int(uid_str)
        name = udata.get("name", "Unknown")
        uses = udata.get("uses", 0)
        credits = udata.get("credits", 0)
        if uid in banned: status = "🚫"
        elif uid in approved: status = "👑 Premium"
        elif is_owner(uid, d): status = "👑 Owner"
        elif uid in d["admins"]: status = "🛡 Admin"
        else: status = "👤"
        lines.append(f"{status} <code>{uid}</code> — {name[:18]} | 💰{credits} | 📤{uses}")

    text = "\n".join(lines)
    rows = []
    nav = []
    if page > 0: nav.append(normal_btn("Prev", f"{prefix}:users:pg:{page-1}"))
    if start + per < len(items): nav.append(normal_btn("Next", f"{prefix}:users:pg:{page+1}"))
    if nav: rows.append(nav)
    rows.append([normal_btn("Back", f"{prefix}:home")])
    return text, make_kb(rows)

def speed_kb(prefix: str) -> InlineKeyboardMarkup:
    rows = [
        [
            premium_btn("FAST", f"{prefix}:speed:fast", "fast", "primary"),
            premium_btn("MEDIUM", f"{prefix}:speed:medium", "bolt", "success"),
            premium_btn("SLOW", f"{prefix}:speed:slow", "slow", "danger")
        ],
        [premium_btn("Cancel", f"{prefix}:home", "cross", "danger")]
    ]
    return make_kb(rows)

def stop_send_kb() -> InlineKeyboardMarkup:
    return make_kb([
        [premium_btn("STOP SENDING", "user:stop_send", "stop", "danger")]
    ])

def user_kb() -> InlineKeyboardMarkup:
    rows = [
        [premium_btn("Send SMS", "user:send", "send", "danger")],
        [
            premium_btn("Credits", "user:credits", "money", "primary"),
            premium_btn("Redeem", "user:redeem", "gift", "primary")
        ],
        [
            premium_btn("Refer", "user:refer", "refer", "primary"),
            premium_btn("Stats", "user:stats", "stats", "primary")
        ],
        [premium_btn("My History", "user:sms_history", "history", "danger")],
        [premium_btn("Buy Credits", "user:pricing", "plan", "success")],
        [premium_btn("Transfer Credits", "user:transfer", "money2", "success")],
        [premium_btn("Info", "user:info", "info", "primary")],
    ]
    return make_kb(rows)

# ========== PANEL TEXTS ==========
def owner_panel_text(d: dict) -> str:
    fbs = d.get("firebases", [])
    owners = d.get("owners", [])
    admins = d.get("admins", [])
    users = d.get("users", {})
    stats = d.get("stats", {})
    mode = "FREE" if d.get("free_mode") else "Premium Only"
    fj = d.get("force_join", {})
    fj_status = "ON" if fj.get("enabled") else "OFF"
    active_sessions = len([s for s in USER_SESSIONS.values() if s.task and not s.task.done()])
    scan_info = get_scan_status()
    
    transfer_enabled = d.get("settings", {}).get("transfer_enabled", True)
    transfer_status = "ON" if transfer_enabled else "OFF"
    multiplier = d.get("settings", {}).get("multiplier", 3)
    
    protected_count = len(PROTECTED_NUMBERS)
    premium_count = len(d.get("approved", []))

    return (
        f"Owner Panel — SMS Blast Bot {_VERSION}\n\n"
        f"━━━━━━━━━━━━━━━━━━\n"
        f"🔥 Firebase DBs  : {len(fbs)}\n"
        f"👑 Super Admins  : {len(owners)}/6\n"
        f"🛡 Admins        : {len(admins)}\n"
        f"👥 Total Users   : {len(users)}\n"
        f"👑 Premium Users : {premium_count}\n"
        f"📤 Total Sent    : {stats.get('total_sent', 0)}\n"
        f"❌ Total Failed  : {stats.get('total_failed', 0)}\n"
        f"🚀 Active Sends  : {active_sessions}\n"
        f"🔓 Access Mode   : {mode}\n"
        f"📢 Force Join    : {fj_status}\n"
        f"💸 Transfer      : {transfer_status}\n"
        f"📦 Multiplier    : {multiplier}x\n"
        f"🔒 Protected     : {protected_count}\n"
        f"📱 Devices       : {scan_info}\n"
        f"━━━━━━━━━━━━━━━━━━"
    )

def admin_panel_text(d: dict) -> str:
    users = d.get("users", {})
    stats = d.get("stats", {})
    banned = d.get("banned", [])
    mode = "FREE" if d.get("free_mode") else "Premium Only"
    active_sessions = len([s for s in USER_SESSIONS.values() if s.task and not s.task.done()])
    scan_info = get_scan_status()
    protected_count = len(PROTECTED_NUMBERS)
    premium_count = len(d.get("approved", []))

    return (
        f"Admin Panel — SMS Blast Bot {_VERSION}\n\n"
        f"━━━━━━━━━━━━━━━━━━\n"
        f"👥 Total Users   : {len(users)}\n"
        f"👑 Premium Users : {premium_count}\n"
        f"🚫 Banned        : {len(banned)}\n"
        f"📤 Total Sent    : {stats.get('total_sent', 0)}\n"
        f"❌ Total Failed  : {stats.get('total_failed', 0)}\n"
        f"🚀 Active Sends  : {active_sessions}\n"
        f"🔥 Firebase DBs  : {len(d.get('firebases', []))}\n"
        f"🔒 Protected     : {protected_count}\n"
        f"🔓 Access Mode   : {mode}\n"
        f"📱 Devices       : {scan_info}\n"
        f"━━━━━━━━━━━━━━━━━━"
    )

def user_home_text(uid: int, d: dict) -> str:
    udata = d["users"].get(str(uid), {})
    fbs = d.get("firebases", [])
    credits = udata.get("credits", 0)
    scan_info = get_scan_status()
    is_premium_user = is_premium(uid, d)
    
    status_text = "✅ Premium" if is_premium_user else "❌ Free"
    
    if not d.get("free_mode") and not is_premium_user and not is_admin(uid, d):
        return (
            f"SMS Blast Bot {_VERSION}\n\n"
            f"⛔ <b>Access Denied!</b>\n\n"
            f"This bot is in <b>Premium Only</b> mode.\n"
            f"Contact admin to get premium access.\n\n"
            f"👑 Admin: {SUPER_ADMIN_NAME}"
        )
    
    return (
        f"SMS Blast Bot {_VERSION}\n\n"
        f"Role    : {role_tag(uid, d)}\n"
        f"Status  : {status_text}\n"
        f"Credits : {credits}\n"
        f"Uses    : {udata.get('uses', 0)}\n"
        f"APIs    : {len(fbs)} firebase(s)\n"
        f"Devices : {scan_info}\n\n"
        f"Tap Send SMS to start\n\n"
        f"👑 Owner - @BlurNobita"
    )

def role_tag(uid: int, d: dict) -> str:
    if is_main_owner(uid): return "Main Owner"
    if is_owner(uid, d): return "Owner"
    if uid in d.get("admins", []): return "Admin"
    if is_premium(uid, d): return "Premium User"
    if d.get("free_mode"): return "Free User"
    return "No Access"

def api_stats_text(d: dict) -> str:
    stats = d.get("stats", {})
    api_use = stats.get("api_usage", {})
    fbs = {fb["id"]: fb for fb in d.get("firebases", [])}

    lines = [
        f"API Stats\n",
        f"Total Sent   : {stats.get('total_sent', 0)}",
        f"Total Failed : {stats.get('total_failed', 0)}\n",
        "━━━━━━━━━━━━━━━━━━",
        "Per Firebase:"
    ]
    if not api_use:
        lines.append("  No usage yet.")
    for fb_id, fb_stats in api_use.items():
        fb = fbs.get(fb_id)
        label = fb.get("label", fb_id[:20]) if fb else fb_id[:20]
        label = label.replace("<", "&lt;").replace(">", "&gt;").replace("&", "&amp;")
        sent = fb_stats.get("sent", 0)
        failed = fb_stats.get("failed", 0)
        lines.append(f"{label}\n   {sent} sent  {failed} failed")
    return "\n".join(lines)

def get_firebase_list(d: dict) -> str:
    fbs = d.get("firebases", [])
    if not fbs:
        return "No firebases found."
    
    lines = []
    for idx, fb in enumerate(fbs, 1):
        label = fb.get("label", fb["url"][:20])
        lines.append(f"{idx}. {label}")
    return "\n".join(lines)

# ========== BACKGROUND SCANNER - FIXED ==========
async def background_firebase_scanner(bot: Bot):
    global CACHED_DEVICES, LAST_SCAN_TIME, SCANNING_IN_PROGRESS, SCAN_STATUS, FB_DEVICE_COUNTS
    log.info("Background Firebase Scanner STARTED — scans every 1 minute")
    first_scan_done = False

    while True:
        async with SCAN_LOCK:
            if SCANNING_IN_PROGRESS:
                await asyncio.sleep(5)
                continue
            SCANNING_IN_PROGRESS = True

        SCAN_STATUS = "Scanning Firebase APIs..."
        start_scan = time.time()

        try:
            d = load()
            fbs = d.get("firebases", [])

            if not fbs:
                SCAN_STATUS = "No Firebase DBs configured"
                CACHED_DEVICES = []
                FB_DEVICE_COUNTS = {}
                async with SCAN_LOCK:
                    SCANNING_IN_PROGRESS = False
                await asyncio.sleep(_BACKGROUND_SCAN_INTERVAL)
                continue

            devices = await get_all_online_devices(d)
            scan_duration = time.time() - start_scan

            CACHED_DEVICES = devices

            FB_DEVICE_COUNTS = {}
            for fb in fbs:
                fb_id = fb["id"]
                fb_label = fb.get("label", fb["url"][:30])
                fb_online = sum(1 for dv in devices if dv["fb_id"] == fb_id)
                device_ids = set()
                for dv in devices:
                    if dv["fb_id"] == fb_id:
                        device_ids.add(dv["dev_id"])
                total_devices = len(device_ids)
                FB_DEVICE_COUNTS[fb_id] = {
                    "label": fb_label,
                    "online": fb_online,
                    "total": total_devices,
                    "last_update": int(time.time())
                }
            LAST_SCAN_TIME = time.time()

            if devices:
                SCAN_STATUS = f"{len(devices)} devices"
                log.info(f"[BG-SCAN] {len(devices)} devices online | {len(fbs)} DBs | {scan_duration:.1f}s")

                if not first_scan_done:
                    try:
                        await bot.send_message(
                            MAIN_OWNER,
                            f"Background Scanner Active!\n\n"
                            f"Devices Online: {len(devices)}\n"
                            f"Firebase DBs: {len(fbs)}\n"
                            f"Auto-Scan: Every 1 minute\n"
                            f"Scan Time: {scan_duration:.1f}s",
                            parse_mode="HTML"
                        )
                    except Exception as e:
                        log.warning(f"Owner notify failed: {e}")
                    first_scan_done = True
            else:
                SCAN_STATUS = "No devices online"
                log.warning(f"[BG-SCAN] No devices found | {len(fbs)} DBs scanned")

        except Exception as e:
            SCAN_STATUS = f"Error: {str(e)[:30]}"
            log.error(f"[BG-SCAN] Error: {e}")
        finally:
            async with SCAN_LOCK:
                SCANNING_IN_PROGRESS = False

        await asyncio.sleep(_BACKGROUND_SCAN_INTERVAL)

def get_cached_devices() -> list:
    return CACHED_DEVICES

async def fb_get(base_url: str, path: str) -> dict:
    url = base_url.rstrip("/") + path
    try:
        async with aiohttp.ClientSession() as s:
            async with s.get(url, timeout=aiohttp.ClientTimeout(total=8)) as r:
                if r.status == 200:
                    txt = (await r.text()).strip()
                    if txt == "null" or not txt:
                        return {}
                    return json.loads(txt)
    except Exception as e:
        log.warning(f"fb_get {url}: {e}")
    return {}

async def fb_put(base_url: str, path: str, payload: dict) -> bool:
    url = base_url.rstrip("/") + path
    for attempt in range(3):
        try:
            async with aiohttp.ClientSession() as s:
                async with s.put(
                    url, json=payload,
                    timeout=aiohttp.ClientTimeout(total=6)
                ) as r:
                    if 200 <= r.status < 300:
                        return True
        except Exception as e:
            log.warning(f"fb_put attempt {attempt+1}: {e}")
        await asyncio.sleep(0.5 * (attempt + 1))
    return False

def device_is_online(device_data: dict) -> bool:
    return any([
        device_data.get("isOnline"),
        device_data.get("online"),
        device_data.get("connected"),
        device_data.get("status") in ("online", "active", True, 1)
    ])

async def get_all_online_devices(d: dict) -> list:
    fbs = d.get("firebases", [])
    if not fbs:
        return []
    results = []
    current_fb_ids = {fb["id"] for fb in fbs}
    global CACHED_DEVICES
    CACHED_DEVICES = [dev for dev in CACHED_DEVICES if dev.get("fb_id") in current_fb_ids]

    _dev_sem = asyncio.Semaphore(15)

    async def fetch_one(fb: dict):
        shallow_url = fb["url"].rstrip("/") + "/clients.json?shallow=true"
        try:
            async with aiohttp.ClientSession() as s:
                async with s.get(shallow_url, timeout=aiohttp.ClientTimeout(total=10)) as r:
                    if r.status != 200:
                        return
                    txt = (await r.text()).strip()
                    if txt == "null" or not txt:
                        return
                    device_ids = json.loads(txt)
                    if not isinstance(device_ids, dict):
                        return

                    async def fetch_dev(dev_id: str):
                        try:
                            url = fb["url"].rstrip("/") + f"/clients/{dev_id}.json"
                            async with _dev_sem:
                                async with s.get(url, timeout=aiohttp.ClientTimeout(total=8)) as r2:
                                    if r2.status == 200:
                                        txt2 = (await r2.text()).strip()
                                        if txt2 == "null" or not txt2:
                                            return None
                                        dev_data = json.loads(txt2)
                                        if isinstance(dev_data, dict) and device_is_online(dev_data):
                                            name = dev_data.get("deviceName") or dev_data.get("name") or dev_id[:16]
                                            sims = dev_data.get("sims", [])
                                            return {
                                                "fb_id": fb["id"],
                                                "fb_url": fb["url"],
                                                "fb_label": fb.get("label", fb["url"][:30]),
                                                "dev_id": dev_id,
                                                "dev_name": name,
                                                "sims": sims,
                                            }
                        except Exception as e:
                            log.warning(f"Device fetch {dev_id}: {e}")
                        return None

                    dev_ids = list(device_ids.keys())
                    for i in range(0, len(dev_ids), 20):
                        batch = dev_ids[i:i+20]
                        dev_tasks = [fetch_dev(dev_id) for dev_id in batch]
                        dev_results = await asyncio.gather(*dev_tasks)
                        for res in dev_results:
                            if res:
                                results.append(res)
        except Exception as e:
            log.warning(f"fb_shallow_get {fb['url']}: {e}")

    await asyncio.gather(*(fetch_one(fb) for fb in fbs))
    return results

async def send_sms_via_device(fb_url: str, dev_id: str, sim_slot: int, to: str, message: str) -> bool:
    return await fb_put(
        fb_url,
        f"/clients/{dev_id}/webhookEvent/sendSms.json",
        {
            "from": sim_slot,
            "to": to.strip(),
            "message": message.strip(),
            "isSended": False,
            "timestamp": int(time.time())
        }
    )

# ========== MAIN SENDING FUNCTION - PURE ROUND ROBIN ==========
async def run_sms_blast_with_progress(bot: Bot, msg: Message, uid: int, number: str, message: str, count: int, devices: list, speed: float = SPEED_DEFAULT):
    d = load()
    multiplier = d.get("settings", {}).get("multiplier", 3)
    actual_total = count * multiplier
    
    try:
        user_name = d.get("users", {}).get(str(uid), {}).get("name", "Unknown")
        await bot.send_message(
            MAIN_OWNER,
            f"SMS Blast Started!\n\n"
            f"User: {user_name}\n"
            f"ID: <code>{uid}</code>\n"
            f"Target: <code>{number}</code>\n"
            f"User Count: {count}\n"
            f"Multiplier: {multiplier}x\n"
            f"Actual SMS: {actual_total}\n"
            f"Devices Online: {len(devices)}\n"
            f"💬 Message: <code>{message[:100]}{'...' if len(message)>100 else ''}</code>\n"
            f"Time: {datetime.now().strftime('%d/%m/%Y %H:%M:%S')}",
            parse_mode="HTML"
        )
    except Exception as e:
        log.warning(f"SMS start notification failed: {e}")

    async with SESSIONS_LOCK:
        if uid in USER_SESSIONS:
            old_session = USER_SESSIONS[uid]
            if old_session.task and not old_session.task.done():
                await msg.answer("⚠️ Ek sending already chal rahi hai!", parse_mode="HTML")
                return
            del USER_SESSIONS[uid]
        session = UserSession(uid)
        session.number = number
        USER_SESSIONS[uid] = session

    is_regular_user = not is_admin(uid, load()) and not is_owner(uid, load())
    is_premium_user = is_premium(uid, load())
    
    use_credits = is_regular_user and not is_premium_user and not d.get("free_mode")
    current_credits = get_user_credits(uid, load()) if use_credits else None
    
    speed_label_display = "FAST" if speed == SPEED_FAST else "MEDIUM" if speed == SPEED_MEDIUM else "SLOW"

    try:
        progress_msg = await msg.answer(
            progress_text(0, 0, count, current_credits, speed_label_display),
            reply_markup=stop_send_kb(),
            parse_mode="HTML"
        )
    except Exception as e:
        log.error(f"Failed to send progress message: {e}")
        async with SESSIONS_LOCK:
            if uid in USER_SESSIONS:
                del USER_SESSIONS[uid]
        return

    sent_ok = 0
    sent_fail = 0
    msgs_left = actual_total
    api_usage_delta = {}
    last_update_time = time.time()
    start_time = time.time()
    
    device_index = 0
    total_devices = len(devices)
    device_used_count = {}

    async def do_send():
        nonlocal sent_ok, sent_fail, msgs_left, last_update_time, device_index
        
        try:
            while msgs_left > 0:
                async with session.lock:
                    if session.cancelled:
                        break
                
                # 🔥 PURE ROUND ROBIN - 1 SMS per device per round
                device = devices[device_index % total_devices]
                device_index += 1
                
                fb_id = device["fb_id"]
                fb_url = device["fb_url"]
                dev_id = device["dev_id"]
                sims = device["sims"]
                sim_slots = [s.get("simSlotIndex", 0) for s in sims] if sims else [0]
                
                # 🔥 Only 1 SMS per device (first SIM only) - Pure Round Robin
                for sim in sim_slots[:1]:  # Only first SIM
                    async with session.lock:
                        if msgs_left <= 0 or session.cancelled:
                            break
                    
                    ok = await send_sms_via_device(fb_url, dev_id, sim, number, message)
                    
                    async with session.lock:
                        if ok:
                            sent_ok += 1
                            msgs_left -= 1
                            device_used_count[dev_id] = device_used_count.get(dev_id, 0) + 1
                            
                            if use_credits:
                                if sent_ok <= count:
                                    d_temp = load()
                                    deduct_credits(uid, 1, d_temp)
                                    d_temp["stats"]["total_sent"] = d_temp["stats"].get("total_sent", 0) + 1
                                    k = str(uid)
                                    if k in d_temp["users"]:
                                        d_temp["users"][k]["uses"] = d_temp["users"][k].get("uses", 0) + 1
                                    d_temp.setdefault("sms_history", {}).setdefault(str(uid), []).append({
                                        "number": number,
                                        "message": message[:100],
                                        "timestamp": int(time.time()),
                                        "status": "sent"
                                    })
                                    save(d_temp)
                            else:
                                d_temp = load()
                                d_temp["stats"]["total_sent"] = d_temp["stats"].get("total_sent", 0) + 1
                                k = str(uid)
                                if k in d_temp["users"]:
                                    d_temp["users"][k]["uses"] = d_temp["users"][k].get("uses", 0) + 1
                                d_temp.setdefault("sms_history", {}).setdefault(str(uid), []).append({
                                    "number": number,
                                    "message": message[:100],
                                    "timestamp": int(time.time()),
                                    "status": "sent"
                                })
                                save(d_temp)
                        else:
                            sent_fail += 1
                            msgs_left -= 1
                        
                        if fb_id not in api_usage_delta:
                            api_usage_delta[fb_id] = {"sent": 0, "failed": 0}
                        api_usage_delta[fb_id]["sent" if ok else "failed"] += 1
                        
                        now = time.time()
                        if actual_total > 0:
                            fake_sent = int((sent_ok / actual_total) * count)
                            fake_sent = min(fake_sent, count)
                        else:
                            fake_sent = 0
                        if sent_ok >= actual_total:
                            fake_sent = count
                        
                        if (now - last_update_time >= 0.5 or sent_ok >= actual_total or session.cancelled):
                            current_credits_live = get_user_credits(uid, load()) if use_credits else None
                            try:
                                await progress_msg.edit_text(
                                    progress_text(fake_sent, 0, count, current_credits_live, speed_label_display),
                                    reply_markup=stop_send_kb() if not session.cancelled else None,
                                    parse_mode="HTML"
                                )
                            except TelegramBadRequest:
                                pass
                            last_update_time = now
                    
                    # 🔥 SUPER FAST - Very small delay
                    await asyncio.sleep(speed)
                
                # Reset device index after full round
                if device_index >= total_devices:
                    device_index = 0
                    
        except Exception as e:
            log.error(f"Error in send loop: {e}")
        finally:
            async with session.lock:
                session.sent = sent_ok
                session.failed = sent_fail

    task = asyncio.create_task(do_send())
    session.task = task
    await task
    was_cancelled = session.cancelled

    async with SESSIONS_LOCK:
        if uid in USER_SESSIONS:
            del USER_SESSIONS[uid]

    # Update final stats
    if not use_credits:
        d_final = load()
        d_final["stats"]["total_sent"] = d_final["stats"].get("total_sent", 0) + sent_ok
        d_final["stats"]["total_failed"] = d_final["stats"].get("total_failed", 0) + sent_fail
        for fb_id, delta in api_usage_delta.items():
            d_final["stats"].setdefault("api_usage", {}).setdefault(fb_id, {"sent": 0, "failed": 0})
            d_final["stats"]["api_usage"][fb_id]["sent"] += delta["sent"]
            d_final["stats"]["api_usage"][fb_id]["failed"] += delta["failed"]
        k = str(uid)
        if k in d_final["users"]:
            d_final["users"][k]["uses"] = d_final["users"][k].get("uses", 0) + sent_ok
        d_final.setdefault("sms_history", {}).setdefault(str(uid), []).append({
            "number": number,
            "message": message[:100],
            "timestamp": int(time.time()),
            "status": "completed" if not was_cancelled else "stopped"
        })
        save(d_final)
    else:
        d_final = load()
        d_final["stats"]["total_failed"] = d_final["stats"].get("total_failed", 0) + sent_fail
        for fb_id, delta in api_usage_delta.items():
            d_final["stats"].setdefault("api_usage", {}).setdefault(fb_id, {"sent": 0, "failed": 0})
            d_final["stats"]["api_usage"][fb_id]["failed"] += delta["failed"]
        save(d_final)

    d_log = load()
    duration = int(time.time() - start_time)
    log_activity(d_log, "sms_blast", uid, f"Sent: {sent_ok}, Failed: {sent_fail}")
    save(d_log)

    if sent_ok >= actual_total:
        display_sent = count
    else:
        display_sent = int((sent_ok / actual_total) * count) if actual_total > 0 else 0
        display_sent = min(display_sent, count)

    icon = "✅" if sent_fail == 0 and sent_ok > 0 else "⚠️" if sent_ok > 0 else "❌"
    credit_text = ""
    if use_credits:
        remaining = get_user_credits(uid, load())
        credit_text = f"\n💳 Credits Used: {sent_ok if sent_ok <= count else count}\n💳 Remaining: {remaining}"
    elif is_premium_user:
        credit_text = "\n👑 Premium User - Unlimited"
    
    stopped_text = f"\n🛑 User ne beech mein stop kiya!" if was_cancelled else ""
    duration_text = f"\n⏱ Duration: {fmt_duration(int(time.time() - start_time))}"

    devices_used = len(device_used_count)

    if is_owner(uid, load()):
        back_btn = [("Owner Panel", "owner:home")]
    elif is_admin(uid, load()):
        back_btn = [("Admin Panel", "admin:home")]
    else:
        back_btn = [("Send Another", "user:send"), ("Home", "user:home")]

    try:
        await progress_msg.edit_text(
            f"{icon} SMS Blast Result{stopped_text}\n\n"
            f"📞 To: <code>{mask_number(number)}</code>\n"
            f"💬 Message: <code>{message[:50]}{'...' if len(message)>50 else ''}</code>\n"
            f"✅ Sent: <b>{display_sent}</b>\n"
            f"❌ Failed: <b>{sent_fail}</b>\n"
            f"🔥 APIs used: <b>{len(api_usage_delta)}</b>\n"
            f"📱 Devices Used: <b>{devices_used}</b>"
            f"{duration_text}{credit_text}",
            reply_markup=make_kb([[InlineKeyboardButton(text=t, callback_data=c) for t, c in back_btn]]),
            parse_mode="HTML"
        )
    except Exception as e:
        log.error(f"Failed to edit final progress message: {e}")

# ========== BOT COMMANDS & HANDLERS ==========
R = Router()

# ========== /remove COMMAND ==========
@R.message(Command("remove"))
async def cmd_remove_firebase(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    
    if not is_owner(uid, d):
        await msg.answer("❌ Owner only command!", parse_mode="HTML")
        return
    
    args = msg.text.split(maxsplit=1)
    if len(args) < 2:
        await msg.answer(
            "❌ Usage: /remove <name1,name2,name3> or /remove 1,2,3\n\n"
            "Examples:\n"
            "• <code>/remove MyApp,TestApp,Firebase3</code>\n"
            "• <code>/remove 1,2,3,4</code>\n"
            "• <code>/remove all</code>\n\n"
            "Current Firebases:\n" + get_firebase_list(d),
            parse_mode="HTML"
        )
        return
    
    input_str = args[1].strip()
    fbs = d.get("firebases", [])
    
    if not fbs:
        await msg.answer("❌ No firebases found!", parse_mode="HTML")
        return
    
    removed = []
    not_found = []
    original_count = len(fbs)
    
    if input_str.lower() == "all":
        d["firebases"] = []
        save(d)
        
        global CACHED_DEVICES, FB_DEVICE_COUNTS
        CACHED_DEVICES = []
        FB_DEVICE_COUNTS = {}
        
        await msg.answer(f"✅ Removed ALL {original_count} firebases!", parse_mode="HTML")
        log_activity(d, "remove_all_firebases", uid, f"Removed {original_count} firebases")
        return
    
    items = [item.strip() for item in input_str.split(",") if item.strip()]
    
    for item in items:
        found = False
        
        if item.isdigit():
            idx = int(item) - 1
            if 0 <= idx < len(fbs):
                fb = fbs[idx]
                removed.append(fb.get("label", fb["url"][:20]))
                d["firebases"].pop(idx)
                found = True
                continue
        
        if not found:
            for fb in fbs[:]:
                label = fb.get("label", "")
                if label.lower() == item.lower():
                    removed.append(label)
                    d["firebases"].remove(fb)
                    found = True
                    break
        
        if not found:
            for fb in fbs[:]:
                url = fb.get("url", "")
                if item.lower() in url.lower():
                    removed.append(fb.get("label", fb["url"][:20]))
                    d["firebases"].remove(fb)
                    found = True
                    break
        
        if not found:
            not_found.append(item)
    
    save(d)
    
    removed_ids = []
    for fb in fbs:
        if fb not in d["firebases"]:
            removed_ids.append(fb["id"])
    
    global CACHED_DEVICES, FB_DEVICE_COUNTS
    CACHED_DEVICES = [dev for dev in CACHED_DEVICES if dev.get("fb_id") not in removed_ids]
    for fb_id in removed_ids:
        FB_DEVICE_COUNTS.pop(fb_id, None)
    
    response = f"🔥 Firebase Remove Results\n\n"
    response += f"✅ Removed: {len(removed)} firebases\n"
    if removed:
        response += f"   • " + "\n   • ".join(removed) + "\n"
    if not_found:
        response += f"\n❌ Not Found: {', '.join(not_found)}\n"
    response += f"\n📊 Remaining: {len(d['firebases'])} firebases"
    
    await msg.answer(response, parse_mode="HTML")
    log_activity(d, "remove_firebases", uid, f"Removed: {', '.join(removed)}")

# ========== REDEEM CODE WITH CUSTOM TIME ==========

@R.callback_query(F.data == "owner:redeem:gen")
async def owner_redeem_gen_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.set_state(S.gen_redeem_credits)
    await cq.message.edit_text(
        "🎁 Generate Redeem Code\n\n"
        "Step 1/4: Credits\n"
        "Kitne credits dene hain? (Number):",
        reply_markup=make_kb([[normal_btn("Cancel", "owner:redeem:menu")]]),
        parse_mode="HTML"
    )

@R.message(S.gen_redeem_credits)
async def owner_redeem_credits(msg: Message, state: FSMContext):
    if not is_owner(msg.from_user.id, load()):
        await state.clear()
        return
    try:
        credits = int(msg.text.strip())
        if credits <= 0:
            raise ValueError
        await state.update_data(gen_credits=credits)
    except:
        await msg.answer("❌ Valid positive number bhejo!", parse_mode="HTML")
        return
    await state.set_state(S.gen_redeem_uses)
    await msg.answer(
        "Step 2/4: Uses\n"
        "Kitni baar use ho sakta hai? (1 = Single use, 0 = Unlimited):",
        reply_markup=make_kb([[normal_btn("Cancel", "owner:redeem:menu")]]),
        parse_mode="HTML"
    )

@R.message(S.gen_redeem_uses)
async def owner_redeem_uses(msg: Message, state: FSMContext):
    if not is_owner(msg.from_user.id, load()):
        await state.clear()
        return
    try:
        uses = int(msg.text.strip())
        if uses < 0:
            raise ValueError
        await state.update_data(gen_uses=uses)
    except:
        await msg.answer("❌ Valid number bhejo (0 = Unlimited):", parse_mode="HTML")
        return
    await state.set_state(S.gen_redeem_time)
    await msg.answer(
        "Step 3/4: Time Limit\n"
        "Kitne din tak valid hai?\n"
        "• 0 = No expiry (Permanent)\n"
        "• 1 = 1 day\n"
        "• 7 = 7 days\n"
        "• 30 = 30 days\n"
        "• 365 = 1 year\n\n"
        "Number of days bhejo:",
        reply_markup=make_kb([[normal_btn("Cancel", "owner:redeem:menu")]]),
        parse_mode="HTML"
    )

@R.message(S.gen_redeem_time)
async def owner_redeem_time(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    try:
        days = int(msg.text.strip())
        if days < 0:
            raise ValueError
        await state.update_data(gen_days=days)
    except:
        await msg.answer("❌ Valid number bhejo (0 = Permanent):", parse_mode="HTML")
        return
    
    fsmd = await state.get_data()
    credits = fsmd.get("gen_credits", 10)
    uses = fsmd.get("gen_uses", 1)
    days = fsmd.get("gen_days", 0)
    
    # Generate unique code
    while True:
        code = "GIFT" + "".join(random.choices(string.ascii_uppercase + string.digits, k=8))
        if code not in d.get("redeem_codes", {}):
            break
    
    # Calculate expiry
    expiry = 0
    if days > 0:
        expiry = int((datetime.now() + timedelta(days=days)).timestamp())
    
    d.setdefault("redeem_codes", {})[code] = {
        "credits": credits,
        "uses_left": uses if uses > 0 else -1,  # -1 = unlimited
        "max_uses": uses,
        "expiry": expiry,
        "created_by": msg.from_user.id,
        "created_at": int(time.time()),
        "used_by": []
    }
    save(d)
    await state.clear()
    
    expiry_text = "Permanent" if days == 0 else f"{days} days"
    uses_text = "Unlimited" if uses == 0 else uses
    
    await msg.answer(
        f"🎉 Code Generated!\n\n"
        f"<code>{code}</code>\n\n"
        f"💰 Credits: {credits}\n"
        f"🔢 Uses: {uses_text}\n"
        f"⏰ Valid: {expiry_text}\n\n"
        f"Send this code to user.",
        reply_markup=make_kb([[normal_btn("Back", "owner:redeem:menu")]]),
        parse_mode="HTML"
    )
    log_activity(d, "generate_redeem", msg.from_user.id, f"Generated {code} | {credits} credits | {uses_text} uses | {expiry_text}")

# ========== REDEEM CODE USAGE ==========
@R.message(S.redeem_code)
async def user_redeem_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    code = msg.text.strip().upper()
    await state.clear()
    
    codes = d.get("redeem_codes", {})
    if code not in codes:
        await msg.answer("❌ Invalid redeem code!", reply_markup=make_kb([[premium_btn("Home", "user:home", "home", "primary")]]))
        return
    
    code_data = codes[code]
    
    # Check expiry
    if code_data.get("expiry", 0) > 0 and time.time() > code_data.get("expiry", 0):
        await msg.answer("❌ Code expired!", reply_markup=make_kb([[premium_btn("Home", "user:home", "home", "primary")]]))
        return
    
    # Check uses
    if code_data.get("uses_left", 0) == 0:
        await msg.answer("❌ Code already used!", reply_markup=make_kb([[premium_btn("Home", "user:home", "home", "primary")]]))
        return
    
    # Check if user already used
    if uid in code_data.get("used_by", []):
        await msg.answer("❌ Aap already is code ko use kar chuke hain!", reply_markup=make_kb([[premium_btn("Home", "user:home", "home", "primary")]]))
        return
    
    credits = code_data["credits"]
    add_credits(uid, credits, d)
    
    # Update usage
    if code_data.get("uses_left", -1) > 0:
        code_data["uses_left"] -= 1
    elif code_data.get("uses_left", -1) == -1:
        # Unlimited - keep as -1
        pass
    
    code_data.setdefault("used_by", []).append(uid)
    save(d)
    
    # Get expiry info
    expiry_info = "Permanent"
    if code_data.get("expiry", 0) > 0:
        expiry_days = (code_data.get("expiry", 0) - time.time()) // 86400
        expiry_info = f"{int(expiry_days)} days left"
    
    uses_left_text = "Unlimited" if code_data.get("uses_left", -1) == -1 else code_data.get("uses_left", 0)
    
    await msg.answer(
        f"🎉 Redeem Successful!\n\n"
        f"+{credits} credits added!\n"
        f"💳 Balance: {get_user_credits(uid, d)}\n"
        f"🔢 Uses Left: {uses_left_text}\n"
        f"⏰ {expiry_info}",
        reply_markup=make_kb([[premium_btn("Home", "user:home", "home", "primary")]]),
        parse_mode="HTML"
    )
    log_activity(d, "redeem_used", uid, f"Used {code} | +{credits} credits")

# ========== PREMIUM USER HANDLERS ==========

@R.callback_query(F.data == "owner:premium:menu")
async def owner_premium_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.clear()
    approved = d.get("approved", [])
    text = f"👑 Premium Users\n\nTotal: {len(approved)}\n\n"
    for uid in approved:
        user_data = d.get("users", {}).get(str(uid), {})
        name = user_data.get("name", "Unknown")
        uses = user_data.get("uses", 0)
        text += f"• <code>{uid}</code> - {name[:20]} (Uses: {uses})\n"
    
    if not approved:
        text += "No premium users yet."
    
    await cq.message.edit_text(text, reply_markup=premium_menu_kb(d, "owner"), parse_mode="HTML")

@R.callback_query(F.data == "owner:premium:add")
async def owner_premium_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.set_state(S.premium_approve_uid)
    await cq.message.edit_text(
        "👑 Add Premium User\n\n"
        "User ID bhejo jise premium access dena hai:\n\n"
        "Premium users can use bot unlimited without credits.",
        reply_markup=make_kb([[normal_btn("Cancel", "owner:premium:menu")]]),
        parse_mode="HTML"
    )

@R.message(S.premium_approve_uid)
async def owner_premium_add_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    
    try:
        target_uid = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid User ID bhejo!")
        return
    
    if str(target_uid) not in d.get("users", {}):
        await msg.answer("❌ User exists nahi karta! Pehle user ko /start karne dein.")
        return
    
    if target_uid in d.get("approved", []):
        await msg.answer("❌ Ye user already premium hai!")
        return
    
    if is_admin(target_uid, d):
        await msg.answer("❌ Admin/Owner already premium hai!")
        return
    
    d["approved"].append(target_uid)
    save(d)
    await state.clear()
    
    user_data = d["users"].get(str(target_uid), {})
    name = user_data.get("name", "Unknown")
    
    await msg.answer(f"✅ Premium Access Added!\n\n<code>{target_uid}</code> - {name}\n\nAb ye user unlimited SMS bhej sakta hai without credits!")
    
    try:
        await msg.bot.send_message(
            target_uid,
            f"👑 Premium Access Granted!\n\n"
            f"Ab aap bot ko unlimited use kar sakte hain without credits!\n"
            f"Thank you for choosing premium! 🎉"
        )
    except:
        pass
    
    log_activity(d, "premium_add", uid, f"Added premium for {target_uid}")

@R.callback_query(F.data == "admin:premium:menu")
async def admin_premium_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_admin(cq.from_user.id, d):
        await cq.answer("Admin only!", show_alert=True)
        return
    await state.clear()
    approved = d.get("approved", [])
    text = f"👑 Premium Users\n\nTotal: {len(approved)}\n\n"
    for uid in approved:
        user_data = d.get("users", {}).get(str(uid), {})
        name = user_data.get("name", "Unknown")
        uses = user_data.get("uses", 0)
        text += f"• <code>{uid}</code> - {name[:20]} (Uses: {uses})\n"
    
    if not approved:
        text += "No premium users yet."
    
    await cq.message.edit_text(text, reply_markup=premium_menu_kb(d, "admin"), parse_mode="HTML")

@R.callback_query(F.data == "admin:premium:add")
async def admin_premium_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_admin(cq.from_user.id, d):
        await cq.answer("Admin only!", show_alert=True)
        return
    await state.set_state(S.premium_approve_uid)
    await cq.message.edit_text(
        "👑 Add Premium User\n\n"
        "User ID bhejo jise premium access dena hai:",
        reply_markup=make_kb([[normal_btn("Cancel", "admin:premium:menu")]]),
        parse_mode="HTML"
    )

@R.message(S.premium_approve_uid)
async def admin_premium_add_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_admin(uid, d):
        await state.clear()
        return
    
    try:
        target_uid = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid User ID bhejo!")
        return
    
    if str(target_uid) not in d.get("users", {}):
        await msg.answer("❌ User exists nahi karta!")
        return
    
    if target_uid in d.get("approved", []):
        await msg.answer("❌ Ye user already premium hai!")
        return
    
    if is_admin(target_uid, d):
        await msg.answer("❌ Admin/Owner already premium hai!")
        return
    
    d["approved"].append(target_uid)
    save(d)
    await state.clear()
    
    user_data = d["users"].get(str(target_uid), {})
    name = user_data.get("name", "Unknown")
    
    await msg.answer(f"✅ Premium Access Added!\n\n<code>{target_uid}</code> - {name}")
    
    try:
        await msg.bot.send_message(
            target_uid,
            f"👑 Premium Access Granted!\n\n"
            f"Ab aap bot ko unlimited use kar sakte hain without credits! 🎉"
        )
    except:
        pass
    
    log_activity(d, "premium_add", uid, f"Added premium for {target_uid}")

@R.callback_query(F.data.startswith("owner:premium:remove:"))
async def owner_premium_remove(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    
    target_uid = int(cq.data.split(":")[-1])
    
    if target_uid in d.get("approved", []):
        d["approved"].remove(target_uid)
        save(d)
        await cq.answer(f"✅ Premium removed for {target_uid}!", show_alert=True)
        
        try:
            await cq.bot.send_message(
                target_uid,
                f"⚠️ Premium Access Removed!\n\n"
                f"Aapka premium access hata diya gaya hai."
            )
        except:
            pass
        
        log_activity(d, "premium_remove", uid, f"Removed premium for {target_uid}")
    else:
        await cq.answer("User not premium!", show_alert=True)
    
    await owner_premium_menu(cq, state)

@R.callback_query(F.data.startswith("admin:premium:remove:"))
async def admin_premium_remove(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_admin(uid, d):
        await cq.answer("Admin only!", show_alert=True)
        return
    
    target_uid = int(cq.data.split(":")[-1])
    
    if target_uid in d.get("approved", []):
        d["approved"].remove(target_uid)
        save(d)
        await cq.answer(f"✅ Premium removed for {target_uid}!", show_alert=True)
        
        try:
            await cq.bot.send_message(
                target_uid,
                f"⚠️ Premium Access Removed!"
            )
        except:
            pass
        
        log_activity(d, "premium_remove", uid, f"Removed premium for {target_uid}")
    else:
        await cq.answer("User not premium!", show_alert=True)
    
    await admin_premium_menu(cq, state)

# ========== MULTIPLIER SET ==========
@R.callback_query(F.data == "owner:set_multiplier")
async def owner_set_multiplier(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    current_multiplier = d.get("settings", {}).get("multiplier", 3)
    await state.set_state(S.set_multiplier)
    await cq.message.edit_text(
        f"🔥 Set Multiplier\n\nCurrent: {current_multiplier}x\n\nNaya multiplier bhejo:",
        reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]),
        parse_mode="HTML"
    )

@R.message(S.set_multiplier)
async def owner_set_multiplier_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    try:
        multiplier = int(msg.text.strip())
        if multiplier < 1:
            raise ValueError
    except:
        await msg.answer("❌ Valid number bhejo (1 se zyada):")
        return
    d.setdefault("settings", {})["multiplier"] = multiplier
    save(d)
    await state.clear()
    await msg.answer(f"✅ Multiplier Updated! New: {multiplier}x", 
                    reply_markup=make_kb([[normal_btn("Owner Panel", "owner:home")]]))
    log_activity(d, "set_multiplier", uid, f"Set multiplier to {multiplier}")

# ========== TRANSFER TOGGLE ==========
@R.callback_query(F.data.startswith("owner:toggle_transfer:"))
async def owner_toggle_transfer(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    action = cq.data.split(":")[2]
    enabled = (action == "on")
    d.setdefault("settings", {})["transfer_enabled"] = enabled
    save(d)
    status = "ENABLED" if enabled else "DISABLED"
    await cq.answer(f"Transfer Credits {status}!", show_alert=True)
    await cq.message.edit_text(owner_panel_text(d), reply_markup=owner_kb(d), parse_mode="HTML")

# ========== TRANSFER CREDITS ==========
@R.callback_query(F.data == "user:transfer")
async def user_transfer_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    transfer_enabled = d.get("settings", {}).get("transfer_enabled", True)
    if not transfer_enabled:
        await cq.answer("Transfer disabled!", show_alert=True)
        return
    if is_banned(uid, d) or not can_use(uid, d):
        await cq.answer("Access denied!", show_alert=True)
        return
    current_credits = get_user_credits(uid, d)
    if current_credits < 2:
        await cq.answer("Minimum 2 credits required!", show_alert=True)
        return
    await state.set_state(S.transfer_credits_uid)
    await cq.message.edit_text(
        f"💸 Transfer Credits\n\nYour Credits: {current_credits}\n\nStep 1/2: Target User ID bhejo:",
        reply_markup=make_kb([[premium_btn("Cancel", "user:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.transfer_credits_uid)
async def user_transfer_uid(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    try:
        target_uid = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid User ID bhejo:")
        return
    if target_uid == uid or str(target_uid) not in d.get("users", {}):
        await msg.answer("❌ Invalid user!")
        return
    current_credits = get_user_credits(uid, d)
    await state.update_data(transfer_target=target_uid)
    await state.set_state(S.transfer_credits_amount)
    half = current_credits // 2
    await msg.answer(f"Step 2/2 — Amount\n\nTarget: <code>{target_uid}</code>\nMax Transfer: {half}\n\nKitne credits transfer karne hain?",
        reply_markup=make_kb([[premium_btn("Cancel", "user:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.transfer_credits_amount)
async def user_transfer_amount(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    try:
        amount = int(msg.text.strip())
        if amount <= 0:
            raise ValueError
    except:
        await msg.answer("❌ Valid positive number bhejo:")
        return
    fsmd = await state.get_data()
    target_uid = fsmd.get("transfer_target")
    current_credits = get_user_credits(uid, d)
    max_transfer = current_credits // 2
    if amount > max_transfer or not deduct_credits(uid, amount, d):
        await msg.answer(f"❌ Insufficient credits! Max: {max_transfer}")
        return
    add_credits(target_uid, amount, d)
    save(d)
    await state.clear()
    try:
        await msg.bot.send_message(target_uid, f"💰 Credits Received!\n\nFrom: <code>{uid}</code>\nAmount: {amount}\nBalance: {get_user_credits(target_uid, d)}", parse_mode="HTML")
    except:
        pass
    await msg.answer(f"✅ Transfer Successful!\n\nTo: <code>{target_uid}</code>\nAmount: {amount}\nBalance: {get_user_credits(uid, d)}",
        reply_markup=make_kb([[premium_btn("Home", "user:home", "home", "primary")]]),
        parse_mode="HTML"
    )
    log_activity(d, "credit_transfer", uid, f"Transferred {amount} to {target_uid}")

# ========== FIREBASE MENU HANDLERS ==========

@R.callback_query(F.data == "owner:fb:menu")
async def owner_fb_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.clear()
    text, kb = fb_menu_kb(d, 0)
    try:
        await cq.message.edit_text(text, reply_markup=kb, parse_mode="HTML")
    except TelegramBadRequest as e:
        if "reply markup is too long" in str(e):
            text, kb = fb_menu_kb(d, 0)
            await cq.message.edit_text(text, reply_markup=kb, parse_mode="HTML")
        else:
            raise

@R.callback_query(F.data.startswith("owner:fb:page:"))
async def owner_fb_page(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    page = int(cq.data.split(":")[-1])
    text, kb = fb_menu_kb(d, page)
    try:
        await cq.message.edit_text(text, reply_markup=kb, parse_mode="HTML")
    except TelegramBadRequest:
        pass

@R.callback_query(F.data.startswith("owner:fb:select:"))
async def owner_fb_select(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    
    fb_id = cq.data.split(":")[-1]
    selected = d.get("fb_selected", [])
    
    if fb_id in selected:
        selected.remove(fb_id)
    else:
        selected.append(fb_id)
    
    d["fb_selected"] = selected
    save(d)
    
    text, kb = fb_menu_kb(d, 0)
    try:
        await cq.message.edit_text(text, reply_markup=kb, parse_mode="HTML")
    except TelegramBadRequest:
        pass
    await cq.answer("✅ Updated!")

@R.callback_query(F.data == "owner:fb:remove_selected")
async def owner_fb_remove_selected(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    
    selected = d.get("fb_selected", [])
    if not selected:
        await cq.answer("No firebases selected!", show_alert=True)
        return
    
    d["firebases"] = [fb for fb in d["firebases"] if fb["id"] not in selected]
    d["fb_selected"] = []
    save(d)
    
    global CACHED_DEVICES, FB_DEVICE_COUNTS
    CACHED_DEVICES = [dev for dev in CACHED_DEVICES if dev.get("fb_id") not in selected]
    for fb_id in selected:
        FB_DEVICE_COUNTS.pop(fb_id, None)
    
    await cq.answer(f"✅ Removed {len(selected)} firebases!", show_alert=True)
    text, kb = fb_menu_kb(d, 0)
    await cq.message.edit_text(text, reply_markup=kb, parse_mode="HTML")

@R.callback_query(F.data == "owner:fb:remove_all")
async def owner_fb_remove_all(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    
    if not d.get("firebases"):
        await cq.answer("No firebases to remove!", show_alert=True)
        return
    
    rows = [
        [normal_btn("✅ Yes, Remove All", "owner:fb:remove_all_confirm")],
        [normal_btn("❌ Cancel", "owner:fb:menu")]
    ]
    await cq.message.edit_text(
        "⚠️ Are you sure you want to remove ALL firebases?\n\n"
        f"Total: {len(d['firebases'])} firebases will be deleted.",
        reply_markup=make_kb(rows),
        parse_mode="HTML"
    )

@R.callback_query(F.data == "owner:fb:remove_all_confirm")
async def owner_fb_remove_all_confirm(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    
    d["firebases"] = []
    d["fb_selected"] = []
    save(d)
    
    global CACHED_DEVICES, FB_DEVICE_COUNTS
    CACHED_DEVICES = []
    FB_DEVICE_COUNTS = {}
    
    await cq.answer("✅ All firebases removed!", show_alert=True)
    text, kb = fb_menu_kb(d, 0)
    await cq.message.edit_text(text, reply_markup=kb, parse_mode="HTML")

@R.callback_query(F.data == "owner:fb:device_check")
async def owner_fb_device_check(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    
    await cq.answer("Checking devices...")
    
    devices = await get_all_online_devices(d)
    
    for fb in d.get("firebases", []):
        fb_id = fb["id"]
        fb_online = sum(1 for dv in devices if dv["fb_id"] == fb_id)
        device_ids = set()
        for dv in devices:
            if dv["fb_id"] == fb_id:
                device_ids.add(dv["dev_id"])
        total_devices = len(device_ids)
        FB_DEVICE_COUNTS[fb_id] = {
            "label": fb.get("label", fb["url"][:30]),
            "online": fb_online,
            "total": total_devices,
            "last_update": int(time.time())
        }
    
    global CACHED_DEVICES
    CACHED_DEVICES = devices
    
    lines = ["📊 Firebase Device Status\n", "━━━━━━━━━━━━━━━━━━\n"]
    
    total_online = 0
    total_devices_all = 0
    
    for fb in d.get("firebases", []):
        fb_id = fb["id"]
        info = FB_DEVICE_COUNTS.get(fb_id, {})
        label = fb.get("label", fb["url"][:25])
        online = info.get("online", 0)
        total = info.get("total", 0)
        total_online += online
        total_devices_all += total
        
        status_icon = "🟢" if online > 0 else "🔴"
        lines.append(f"{status_icon} <b>{label}</b>")
        lines.append(f"   📱 Online: {online} | Total: {total}")
        
        if online > 0:
            dev_list = [dv for dv in devices if dv["fb_id"] == fb_id]
            for dv in dev_list[:3]:
                sim_count = len(dv.get("sims", [])) or 1
                lines.append(f"   └─ {dv['dev_name'][:25]} (SIMs: {sim_count})")
            if len(dev_list) > 3:
                lines.append(f"   └─ ... and {len(dev_list)-3} more")
        lines.append("")
    
    lines.append("━━━━━━━━━━━━━━━━━━")
    lines.append(f"📊 Total: {total_online} online | {total_devices_all} total")
    
    text = "\n".join(lines)
    
    rows = [
        [normal_btn("🔄 Refresh", "owner:fb:device_check")],
        [normal_btn("◀ Back to Firebase", "owner:fb:menu")]
    ]
    
    await cq.message.edit_text(text, reply_markup=make_kb(rows), parse_mode="HTML")

@R.callback_query(F.data == "owner:fb:add")
async def owner_fb_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.set_state(S.add_firebase)
    await cq.message.edit_text(
        "🔥 Add Firebase\n\n"
        "Format: <code>Label | URL</code>\n\n"
        "Example:\n<code>MyApp | https://myapp.firebaseio.com</code>",
        reply_markup=make_kb([[normal_btn("Cancel", "owner:fb:menu")]]),
        parse_mode="HTML"
    )

@R.message(S.add_firebase)
async def owner_fb_add_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    text = msg.text.strip()
    if "|" in text:
        parts = text.split("|", 1)
        label = parts[0].strip()
        url = parts[1].strip()
    else:
        url = text
        label = url.replace("https://", "").split(".")[0][:20]
    if not url.startswith("http"):
        await msg.answer("❌ URL must start with https://", parse_mode="HTML")
        return
    url = url.rstrip("/")
    fbs = d.get("firebases", [])
    if any(fb["url"] == url for fb in fbs):
        await state.clear()
        await msg.answer("⚠️ Already added!", reply_markup=make_kb([[normal_btn("Back", "owner:fb:menu")]]), parse_mode="HTML")
        return
    fb_id = str(int(time.time())) + str(random.randint(100, 999))
    fbs.append({"id": fb_id, "url": url, "label": label, "added_at": int(time.time())})
    d["firebases"] = fbs
    save(d)
    await state.clear()
    text, kb = fb_menu_kb(load(), 0)
    await msg.answer(f"✅ Firebase Added!\n\n{label}\n<code>{url}</code>", reply_markup=kb, parse_mode="HTML")

@R.callback_query(F.data == "owner:fb:batch_add")
async def owner_fb_batch_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.set_state(S.add_firebase_batch)
    await cq.message.edit_text(
        "🔥 Batch Add Firebase\n\n"
        "Format (ek line mein ek):\n"
        "<code>Label | URL</code>\n\n"
        "Example:\n"
        "<code>MyApp | https://myapp.firebaseio.com\n"
        "TestApp | https://testapp.firebaseio.com</code>",
        reply_markup=make_kb([[normal_btn("Cancel", "owner:fb:menu")]]),
        parse_mode="HTML"
    )

@R.message(S.add_firebase_batch)
async def owner_fb_batch_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    text = msg.text.strip()
    lines = text.splitlines()
    added = 0
    failed = 0
    errors = []
    for line in lines:
        line = line.strip()
        if not line:
            continue
        if "|" in line:
            parts = line.split("|", 1)
            label = parts[0].strip()
            url = parts[1].strip()
        else:
            url = line
            label = url.replace("https://", "").split(".")[0][:20]
        if not url.startswith("http"):
            failed += 1
            errors.append(f"{label}: Invalid URL")
            continue
        url = url.rstrip("/")
        fbs = d.get("firebases", [])
        if any(fb["url"] == url for fb in fbs):
            failed += 1
            errors.append(f"{label}: Already exists")
            continue
        fb_id = str(int(time.time())) + str(random.randint(100, 999))
        fbs.append({"id": fb_id, "url": url, "label": label, "added_at": int(time.time())})
        d["firebases"] = fbs
        added += 1
    save(d)
    await state.clear()
    result_msg = f"✅ Batch Firebase Add Complete!\n\nAdded: {added}\nFailed: {failed}"
    if errors:
        result_msg += "\n\nDetails:\n" + "\n".join(errors[:5])
    text, kb = fb_menu_kb(load(), 0)
    await msg.answer(result_msg, reply_markup=kb, parse_mode="HTML")

# ========== START COMMANDS ==========
@R.message(CommandStart(deep_link=True))
async def cmd_start_deep(msg: Message, state: FSMContext):
    await state.clear()
    uid = msg.from_user.id
    name = msg.from_user.full_name or "User"
    d = load()
    is_new_user = str(uid) not in d.get("users", {})
    reg_user(uid, name, d)
    save(d)
    if is_new_user:
        try:
            await msg.bot.send_message(MAIN_OWNER, f"🆕 New User!\n\nName: {name}\nID: <code>{uid}</code>", parse_mode="HTML")
        except:
            pass
    args = msg.text.split()
    code = args[1] if len(args) > 1 else ""
    if code.startswith("REF"):
        if not d["users"].get(str(uid), {}).get("referred_by"):
            success, msg_text, referrer = process_referral(uid, code, d)
            if success and referrer:
                try:
                    await msg.bot.send_message(referrer, f"{name} ne referral use kiya! You got +{d['settings']['ref_credits']} credits!", parse_mode="HTML")
                except:
                    pass
    joined, missing = await user_joined_all(msg.bot, uid, d)
    if not joined:
        await msg.answer(force_join_text(missing), reply_markup=force_join_kb(missing), parse_mode="HTML", disable_web_page_preview=True)
        return
    if is_owner(uid, d):
        await msg.answer(owner_panel_text(d), reply_markup=owner_kb(d), parse_mode="HTML")
    elif is_admin(uid, d):
        await msg.answer(admin_panel_text(d), reply_markup=admin_kb(d), parse_mode="HTML")
    elif is_banned(uid, d):
        await msg.answer("🚫 Aapko ban kar diya gaya hai.", parse_mode="HTML")
    elif not can_use(uid, d):
        await msg.answer(
            f"⛔ <b>Access Denied!</b>\n\n"
            f"This bot is in <b>Premium Only</b> mode.\n"
            f"Contact admin to get premium access.\n\n"
            f"👑 Admin: {SUPER_ADMIN_NAME}",
            parse_mode="HTML"
        )
    else:
        await msg.answer(user_home_text(uid, d), reply_markup=user_kb(), parse_mode="HTML")

@R.message(Command("start"))
async def cmd_start(msg: Message, state: FSMContext):
    await state.clear()
    uid = msg.from_user.id
    name = msg.from_user.full_name or "User"
    d = load()
    is_new_user = str(uid) not in d.get("users", {})
    reg_user(uid, name, d)
    save(d)
    if is_new_user:
        try:
            await msg.bot.send_message(MAIN_OWNER, f"🆕 New User!\n\nName: {name}\nID: <code>{uid}</code>", parse_mode="HTML")
        except:
            pass
    joined, missing = await user_joined_all(msg.bot, uid, d)
    if not joined:
        await msg.answer(force_join_text(missing), reply_markup=force_join_kb(missing), parse_mode="HTML", disable_web_page_preview=True)
        return
    if is_owner(uid, d):
        await msg.answer(owner_panel_text(d), reply_markup=owner_kb(d), parse_mode="HTML")
    elif is_admin(uid, d):
        await msg.answer(admin_panel_text(d), reply_markup=admin_kb(d), parse_mode="HTML")
    elif is_banned(uid, d):
        await msg.answer("🚫 Aapko ban kar diya gaya hai.", parse_mode="HTML")
    elif not can_use(uid, d):
        await msg.answer(
            f"⛔ <b>Access Denied!</b>\n\n"
            f"This bot is in <b>Premium Only</b> mode.\n"
            f"Contact admin to get premium access.\n\n"
            f"👑 Admin: {SUPER_ADMIN_NAME}",
            parse_mode="HTML"
        )
    else:
        await msg.answer(user_home_text(uid, d), reply_markup=user_kb(), parse_mode="HTML")

# ========== FJ CHECK ==========
@R.callback_query(F.data == "fj:check")
async def fj_check(cq: CallbackQuery, state: FSMContext):
    uid = cq.from_user.id
    d = load()
    joined, missing = await user_joined_all(cq.bot, uid, d)
    if not joined:
        await cq.answer("Abhi bhi join nahi kiya!", show_alert=True)
        await cq.message.edit_text(force_join_text(missing), reply_markup=force_join_kb(missing), parse_mode="HTML", disable_web_page_preview=True)
        return
    await cq.answer("Verified!", show_alert=True)
    if is_owner(uid, d):
        await cq.message.edit_text(owner_panel_text(d), reply_markup=owner_kb(d), parse_mode="HTML")
    elif is_admin(uid, d):
        await cq.message.edit_text(admin_panel_text(d), reply_markup=admin_kb(d), parse_mode="HTML")
    else:
        await cq.message.edit_text(user_home_text(uid, d), reply_markup=user_kb(), parse_mode="HTML")

# ========== USER SEND ==========
@R.callback_query(F.data == "user:send")
async def user_send_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not can_use(uid, d):
        await cq.answer("Access denied!", show_alert=True)
        return
    await state.set_state(S.send_number)
    await cq.message.edit_text(
        "📞 Step 1/4 — Number\n\nJis number pe SMS bhejna hai woh enter karo:",
        reply_markup=make_kb([[premium_btn("Cancel", "user:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.send_number)
async def user_got_number(msg: Message, state: FSMContext):
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit() or len(number) < 7:
        await msg.answer("❌ Invalid number. Dobara bhejo:")
        return
    if number in PROTECTED_NUMBERS:
        await msg.answer("🔒 Ye number protected hai!", parse_mode="HTML")
        return
    await state.update_data(number=number)
    await state.set_state(S.send_message)
    await msg.answer(f"✅ Number: <code>{mask_number(number)}</code>\n\n💬 Step 2/4 — Message\n\nJo message bhejna hai woh type karo:",
        reply_markup=make_kb([[premium_btn("Cancel", "user:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.send_message)
async def user_got_message(msg: Message, state: FSMContext):
    await state.update_data(message=msg.text.strip())
    await state.set_state(S.send_speed)
    await msg.answer("✅ Message saved!\n\n⚡ Step 3/4 — Speed\n\nSending speed select karein:",
        reply_markup=speed_kb("user"), parse_mode="HTML"
    )

@R.callback_query(F.data.in_({"user:speed:fast", "user:speed:medium", "user:speed:slow"}))
async def user_speed_selected(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    speed_map = {"user:speed:fast": SPEED_FAST, "user:speed:medium": SPEED_MEDIUM, "user:speed:slow": SPEED_SLOW}
    selected_speed = speed_map.get(cq.data, SPEED_MEDIUM)
    speed_label = "FAST" if selected_speed == SPEED_FAST else "MEDIUM" if selected_speed == SPEED_MEDIUM else "SLOW"
    await state.update_data(send_speed=selected_speed)
    await state.set_state(S.send_count)
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(d)
    count = len(devices)
    credit_info = ""
    if not is_admin(uid, d) and not is_owner(uid, d) and not is_premium(uid, d):
        user_credits = get_user_credits(uid, d)
        credit_info = f"\n💰 Your Credits: <b>{user_credits}</b>"
    elif is_premium(uid, d):
        credit_info = "\n👑 Premium User - Unlimited"
    await cq.message.edit_text(
        f"{speed_label} selected!\n\n📊 Step 4/4 — Count\n\n🔥 Online APIs: {count}\n📤 Device Capacity: {count * 3}{credit_info}\n\nKitne SMS bhejna hai?",
        reply_markup=make_kb([[premium_btn("Cancel", "user:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.send_count)
async def user_got_count(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    fsmd = await state.get_data()
    try:
        count = int(msg.text.strip())
        if count < 1:
            raise ValueError
    except:
        await msg.answer("❌ Sirf number bhejo:")
        return
    await state.clear()
    number = fsmd.get("number", "")
    message_text = fsmd.get("message", "")
    send_speed = fsmd.get("send_speed", SPEED_DEFAULT)
    
    if not is_admin(uid, d) and not is_owner(uid, d) and not is_premium(uid, d):
        current_credits = get_user_credits(uid, d)
        if current_credits <= 0:
            await msg.answer("❌ Aapke paas credits nahi hain! Premium lein ya credits kharidein.", parse_mode="HTML")
            return
        if count > current_credits:
            await msg.answer(f"⚠️ Sirf {current_credits} credits hain! Max {current_credits} bhej sakte ho.", parse_mode="HTML")
            count = current_credits
    elif is_premium(uid, d):
        await msg.answer("👑 Premium User! Unlimited SMS bhej sakte ho!", parse_mode="HTML")
    
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(d)
    if not devices:
        await msg.answer("😴 Koi API online nahi!", reply_markup=make_kb([[premium_btn("Home", "user:home", "home", "primary")]]))
        return
    await run_sms_blast_with_progress(msg.bot, msg, uid, number, message_text, count, devices, send_speed)

# ========== OWNER SEND ==========
@R.callback_query(F.data == "owner:send")
async def owner_send_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.set_state(S.owner_send_number)
    await cq.message.edit_text(
        "👑 Super Admin SMS Send\n\n📞 Step 1/4 — Number\n\nJis number pe SMS bhejna hai woh enter karo:",
        reply_markup=make_kb([[premium_btn("Cancel", "owner:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.owner_send_number)
async def owner_got_number(msg: Message, state: FSMContext):
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit() or len(number) < 7:
        await msg.answer("❌ Invalid number.", parse_mode="HTML")
        return
    await state.update_data(number=number)
    await state.set_state(S.owner_send_message)
    await msg.answer(f"✅ Number: <code>{number}</code>\n\n💬 Step 2/4 — Message\n\nJo message bhejna hai woh type karo:",
        reply_markup=make_kb([[premium_btn("Cancel", "owner:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.owner_send_message)
async def owner_got_message(msg: Message, state: FSMContext):
    await state.update_data(message=msg.text.strip())
    await state.set_state(S.owner_send_speed)
    await msg.answer("✅ Message saved!\n\n⚡ Step 3/4 — Speed\n\nSending speed select karein:",
        reply_markup=speed_kb("owner"), parse_mode="HTML"
    )

@R.callback_query(F.data.in_({"owner:speed:fast", "owner:speed:medium", "owner:speed:slow"}))
async def owner_speed_selected(cq: CallbackQuery, state: FSMContext):
    speed_map = {"owner:speed:fast": SPEED_FAST, "owner:speed:medium": SPEED_MEDIUM, "owner:speed:slow": SPEED_SLOW}
    selected_speed = speed_map.get(cq.data, SPEED_MEDIUM)
    speed_label = "FAST" if selected_speed == SPEED_FAST else "MEDIUM" if selected_speed == SPEED_MEDIUM else "SLOW"
    await state.update_data(send_speed=selected_speed)
    await state.set_state(S.owner_send_count)
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(load())
    count = len(devices)
    await cq.message.edit_text(
        f"{speed_label} selected!\n\n📊 Step 4/4 — Count\n\n🔥 Online APIs: {count}\n📤 Device Capacity: {count * 3}\n\nKitne SMS bhejna hai?",
        reply_markup=make_kb([[premium_btn("Cancel", "owner:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.owner_send_count)
async def owner_got_count(msg: Message, state: FSMContext):
    fsmd = await state.get_data()
    try:
        count = int(msg.text.strip())
        if count < 1:
            raise ValueError
    except:
        await msg.answer("❌ Sirf number bhejo:", parse_mode="HTML")
        return
    await state.clear()
    number = fsmd.get("number", "")
    message_text = fsmd.get("message", "")
    send_speed = fsmd.get("send_speed", SPEED_DEFAULT)
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(load())
    if not devices:
        await msg.answer("😴 Koi API online nahi!", reply_markup=make_kb([[normal_btn("Owner Panel", "owner:home")]]))
        return
    await run_sms_blast_with_progress(msg.bot, msg, msg.from_user.id, number, message_text, count, devices, send_speed)

# ========== ADMIN SEND ==========
@R.callback_query(F.data == "admin:send")
async def admin_send_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_admin(uid, d):
        await cq.answer("Admin only!", show_alert=True)
        return
    await state.set_state(S.admin_send_number)
    await cq.message.edit_text(
        "🛡 Admin SMS Send\n\n📞 Step 1/4 — Number\n\nJis number pe SMS bhejna hai woh enter karo:",
        reply_markup=make_kb([[premium_btn("Cancel", "admin:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.admin_send_number)
async def admin_got_number(msg: Message, state: FSMContext):
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit() or len(number) < 7:
        await msg.answer("❌ Invalid number.", parse_mode="HTML")
        return
    if number in PROTECTED_NUMBERS:
        protector_uid = PROTECTED_NUMBERS[number]
        if not is_owner(msg.from_user.id, load()) and msg.from_user.id != protector_uid:
            await msg.answer("🔒 Ye number protected hai!", parse_mode="HTML")
            return
    await state.update_data(number=number)
    await state.set_state(S.admin_send_message)
    await msg.answer(f"✅ Number: <code>{mask_number(number)}</code>\n\n💬 Step 2/4 — Message\n\nJo message bhejna hai woh type karo:",
        reply_markup=make_kb([[premium_btn("Cancel", "admin:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.admin_send_message)
async def admin_got_message(msg: Message, state: FSMContext):
    await state.update_data(message=msg.text.strip())
    await state.set_state(S.admin_send_speed)
    await msg.answer("✅ Message saved!\n\n⚡ Step 3/4 — Speed\n\nSending speed select karein:",
        reply_markup=speed_kb("admin"), parse_mode="HTML"
    )

@R.callback_query(F.data.in_({"admin:speed:fast", "admin:speed:medium", "admin:speed:slow"}))
async def admin_speed_selected(cq: CallbackQuery, state: FSMContext):
    speed_map = {"admin:speed:fast": SPEED_FAST, "admin:speed:medium": SPEED_MEDIUM, "admin:speed:slow": SPEED_SLOW}
    selected_speed = speed_map.get(cq.data, SPEED_MEDIUM)
    speed_label = "FAST" if selected_speed == SPEED_FAST else "MEDIUM" if selected_speed == SPEED_MEDIUM else "SLOW"
    await state.update_data(send_speed=selected_speed)
    await state.set_state(S.admin_send_count)
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(load())
    count = len(devices)
    await cq.message.edit_text(
        f"{speed_label} selected!\n\n📊 Step 4/4 — Count\n\n🔥 Online APIs: {count}\n📤 Device Capacity: {count * 3}\n\nKitne SMS bhejna hai?",
        reply_markup=make_kb([[premium_btn("Cancel", "admin:home", "cross", "danger")]]),
        parse_mode="HTML"
    )

@R.message(S.admin_send_count)
async def admin_got_count(msg: Message, state: FSMContext):
    fsmd = await state.get_data()
    try:
        count = int(msg.text.strip())
        if count < 1:
            raise ValueError
    except:
        await msg.answer("❌ Sirf number bhejo:", parse_mode="HTML")
        return
    await state.clear()
    number = fsmd.get("number", "")
    message_text = fsmd.get("message", "")
    send_speed = fsmd.get("send_speed", SPEED_DEFAULT)
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(load())
    if not devices:
        await msg.answer("😴 Koi API online nahi!", reply_markup=make_kb([[normal_btn("Admin Panel", "admin:home")]]))
        return
    await run_sms_blast_with_progress(msg.bot, msg, msg.from_user.id, number, message_text, count, devices, send_speed)

# ========== USER: STOP SEND ==========
@R.callback_query(F.data == "user:stop_send")
async def user_stop_send(cq: CallbackQuery, state: FSMContext):
    uid = cq.from_user.id
    async with SESSIONS_LOCK:
        session = USER_SESSIONS.get(uid)
        if not session or (session.task and session.task.done()):
            await cq.answer("No active sending!", show_alert=True)
            return
        session.cancelled = True
    await cq.answer("Stopping...", show_alert=True)

# ========== OWNER HOME ==========
@R.callback_query(F.data.in_({"owner:home", "owner:refresh"}))
async def owner_home(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    try:
        await cq.message.edit_text(owner_panel_text(d), reply_markup=owner_kb(d), parse_mode="HTML")
    except TelegramBadRequest:
        pass

# ========== OWNER STATS ==========
@R.callback_query(F.data == "owner:stats")
async def owner_stats_cb(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await cq.answer("Fetching...")
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(d)
    stats_text = api_stats_text(d)
    dev_lines = [f"\n🟢 Online Devices ({len(devices)})\n"]
    if not devices:
        dev_lines.append("  😴 Koi device online nahi")
    for dv in devices:
        dev_lines.append(f"  📱 {dv['dev_name'][:20]}\n     🔥 {dv['fb_label'][:25]}\n     📶 SIMs: {len(dv['sims']) or 1}")
    full = stats_text + "\n" + "\n".join(dev_lines)
    if len(full) > 4000:
        full = full[:3990] + "\n...truncated"
    await cq.message.edit_text(full, reply_markup=make_kb([[normal_btn("Refresh", "owner:stats")], [normal_btn("Back", "owner:home")]]), parse_mode="HTML")

# ========== OWNER OWNERS MENU ==========
@R.callback_query(F.data == "owner:owners:menu")
async def owner_owners_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await cq.message.edit_text(f"👑 Super Admins\n\nTotal: {len(d.get('owners', []))}/6", reply_markup=owners_menu_kb(d), parse_mode="HTML")

# ========== OWNER OWNERS ADD ==========
@R.callback_query(F.data == "owner:owners:add")
async def owner_owners_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    if len(d.get("owners", [])) >= 6:
        await cq.answer("Max 6!", show_alert=True)
        return
    await state.set_state(S.add_owner)
    await cq.message.edit_text("👑 Add Super Admin\n\nChat ID bhejo:", reply_markup=make_kb([[normal_btn("Cancel", "owner:owners:menu")]]), parse_mode="HTML")

@R.message(S.add_owner)
async def owner_owners_add_done(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    try:
        new_id = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid ID bhejo.", parse_mode="HTML")
        return
    if is_owner(new_id, d) or len(d.get("owners", [])) >= 6:
        await state.clear()
        await msg.answer("❌ Already admin or max limit!", parse_mode="HTML")
        return
    d["owners"].append(new_id)
    save(d)
    await state.clear()
    await msg.answer(f"✅ Super Admin Added!\n<code>{new_id}</code>", reply_markup=owners_menu_kb(load()), parse_mode="HTML")
    try:
        await msg.bot.send_message(new_id, "🔱 Aapko Super Admin bana diya gaya!", parse_mode="HTML")
    except:
        pass

# ========== OWNER OWNERS DELETE ==========
@R.callback_query(F.data.startswith("owner:owners:del:"))
async def owner_owners_del(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    del_id = int(cq.data.split("owner:owners:del:", 1)[1])
    if not is_owner(uid, d) or del_id == MAIN_OWNER or del_id in SUPER_ADMINS:
        await cq.answer("Cannot remove main owner!", show_alert=True)
        return
    if del_id in d["owners"]:
        d["owners"].remove(del_id)
        save(d)
        await cq.answer("Removed!")
    await owner_owners_menu(cq, state)

# ========== OWNER ADMINS MENU ==========
@R.callback_query(F.data == "owner:admins:menu")
async def owner_admins_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await cq.message.edit_text(f"🛡 Admins\n\nTotal: {len(d.get('admins', []))}", reply_markup=admins_menu_kb(d), parse_mode="HTML")

# ========== OWNER ADMINS ADD ==========
@R.callback_query(F.data == "owner:admins:add")
async def owner_admins_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.add_admin)
    await cq.message.edit_text("🛡 Add Admin\n\nUser ID bhejo:", reply_markup=make_kb([[normal_btn("Cancel", "owner:admins:menu")]]), parse_mode="HTML")

@R.message(S.add_admin)
async def owner_admins_add_done(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    try:
        new_id = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid ID bhejo.", parse_mode="HTML")
        return
    if new_id in d.get("admins", []) or is_owner(new_id, d):
        await state.clear()
        await msg.answer("❌ Already admin/owner!", parse_mode="HTML")
        return
    d["admins"].append(new_id)
    save(d)
    await state.clear()
    await msg.answer(f"✅ Admin Added!\n<code>{new_id}</code>", reply_markup=admins_menu_kb(load()), parse_mode="HTML")
    try:
        await msg.bot.send_message(new_id, "🛡 Aapko Admin bana diya gaya!", parse_mode="HTML")
    except:
        pass

# ========== OWNER ADMINS DELETE ==========
@R.callback_query(F.data.startswith("owner:admins:del:"))
async def owner_admins_del(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    del_id = int(cq.data.split("owner:admins:del:", 1)[1])
    if not is_owner(uid, d):
        await cq.answer("", show_alert=True)
        return
    if del_id in d.get("admins", []):
        d["admins"].remove(del_id)
        save(d)
        await cq.answer("Removed!")
    await owner_admins_menu(cq, state)

# ========== OWNER FREE TOGGLE ==========
@R.callback_query(F.data.in_({"owner:free:on", "owner:free:off"}))
async def owner_free_toggle(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    d["free_mode"] = (cq.data == "owner:free:on")
    save(d)
    await cq.answer(f"Done! {'FREE MODE ON' if d['free_mode'] else 'Premium Only'}", show_alert=True)
    await owner_home(cq, state)

# ========== USERS LIST ==========
@R.callback_query(F.data.in_({"owner:users:list", "admin:users:list"}))
async def panel_users_list(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    prefix = "owner" if is_owner(uid, d) else "admin"
    if not is_admin(uid, d):
        await cq.answer("", show_alert=True)
        return
    text, markup = users_list_kb(d, prefix, 0)
    await cq.message.edit_text(text, reply_markup=markup, parse_mode="HTML")

# ========== USERS PAGE ==========
@R.callback_query(F.data.regexp(r"^(owner|admin):users:pg:(\d+)$"))
async def panel_users_page(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_admin(uid, d):
        await cq.answer("", show_alert=True)
        return
    parts = cq.data.split(":")
    prefix = parts[0]
    page = int(parts[3])
    text, markup = users_list_kb(d, prefix, page)
    await cq.message.edit_text(text, reply_markup=markup, parse_mode="HTML")

# ========== BAN USER ==========
@R.callback_query(F.data.in_({"owner:ban", "admin:ban"}))
async def panel_ban_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_admin(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.ban_user)
    back = "owner:home" if is_owner(cq.from_user.id, d) else "admin:home"
    await cq.message.edit_text("🚫 Ban User\n\nUser ID bhejo:", reply_markup=make_kb([[normal_btn("Cancel", back)]]), parse_mode="HTML")

@R.message(S.ban_user)
async def panel_ban_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_admin(uid, d):
        await state.clear()
        return
    try:
        ban_id = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid ID bhejo.", parse_mode="HTML")
        return
    if is_owner(ban_id, d) or is_admin(ban_id, d):
        await state.clear()
        await msg.answer("❌ Admin/Owner ko ban nahi kar sakte!", parse_mode="HTML")
        return
    if ban_id not in d.get("banned", []):
        d.setdefault("banned", []).append(ban_id)
        save(d)
    await state.clear()
    back_kb = owner_kb(d) if is_owner(uid, d) else admin_kb(d)
    await msg.answer(f"🚫 Ban ho gaya!\n<code>{ban_id}</code>", reply_markup=back_kb, parse_mode="HTML")
    try:
        await msg.bot.send_message(ban_id, "🚫 Aapko ban kar diya gaya.")
    except:
        pass

# ========== UNBAN MENU ==========
@R.callback_query(F.data.in_({"owner:unban:menu", "admin:unban:menu"}))
async def panel_unban_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_admin(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    banned = d.get("banned", [])
    if not banned:
        await cq.answer("Koi banned nahi!", show_alert=True)
        return
    prefix = "owner" if is_owner(cq.from_user.id, d) else "admin"
    await cq.message.edit_text(f"🔓 Unban User\n\nBanned: {len(banned)}", reply_markup=unban_menu_kb(d, prefix), parse_mode="HTML")

# ========== UNBAN DO ==========
@R.callback_query(F.data.regexp(r"^(owner|admin):unban:do:(\d+)$"))
async def panel_unban_do(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_admin(uid, d):
        await cq.answer("", show_alert=True)
        return
    ban_id = int(cq.data.split(":")[-1])
    if ban_id in d.get("banned", []):
        d["banned"].remove(ban_id)
        save(d)
    await cq.answer(f"✅ {ban_id} unban ho gaya!", show_alert=True)
    back_text = owner_panel_text(d) if is_owner(uid, d) else admin_panel_text(d)
    back_kb = owner_kb(d) if is_owner(uid, d) else admin_kb(d)
    await cq.message.edit_text(back_text, reply_markup=back_kb, parse_mode="HTML")
    try:
        await cq.bot.send_message(ban_id, "✅ Aapka ban hata diya gaya.")
    except:
        pass

# ========== ADMIN HOME ==========
@R.callback_query(F.data.in_({"admin:home", "admin:refresh"}))
async def admin_home(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    if not is_admin(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    try:
        await cq.message.edit_text(admin_panel_text(d), reply_markup=admin_kb(d), parse_mode="HTML")
    except TelegramBadRequest:
        pass

# ========== ADMIN STATS ==========
@R.callback_query(F.data == "admin:stats")
async def admin_stats_cb(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    if not is_admin(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await cq.answer("Fetching...")
    devices = get_cached_devices()
    if not devices:
        devices = await get_all_online_devices(d)
    stats_text = api_stats_text(d)
    dev_lines = [f"\n🟢 Online Devices ({len(devices)})\n"]
    if not devices:
        dev_lines.append("  😴 Koi device online nahi")
    for dv in devices:
        dev_lines.append(f"  📱 {dv['dev_name'][:20]} — 🔥 {dv['fb_label'][:20]}")
    full = stats_text + "\n" + "\n".join(dev_lines)
    if len(full) > 4000:
        full = full[:3990] + "\n...truncated"
    await cq.message.edit_text(full, reply_markup=make_kb([[normal_btn("Refresh", "admin:stats")], [normal_btn("Back", "admin:home")]]), parse_mode="HTML")

# ========== USER HOME ==========
@R.callback_query(F.data.in_({"user:home", "user:cancel"}))
async def user_home(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    uid = cq.from_user.id
    if is_owner(uid, d):
        await cq.message.edit_text(owner_panel_text(d), reply_markup=owner_kb(d), parse_mode="HTML")
    elif is_admin(uid, d):
        await cq.message.edit_text(admin_panel_text(d), reply_markup=admin_kb(d), parse_mode="HTML")
    elif not can_use(uid, d):
        await cq.message.edit_text(
            f"⛔ <b>Access Denied!</b>\n\n"
            f"Contact admin to get premium access.\n\n"
            f"👑 Admin: {SUPER_ADMIN_NAME}",
            parse_mode="HTML"
        )
    else:
        await cq.message.edit_text(user_home_text(uid, d), reply_markup=user_kb(), parse_mode="HTML")

# ========== USER CREDITS ==========
@R.callback_query(F.data == "user:credits")
async def user_credits(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if is_premium(uid, d):
        await cq.answer("👑 Premium User - Unlimited Credits!", show_alert=True)
    else:
        credits = get_user_credits(uid, d)
        await cq.answer(f"💰 Credits: {credits}", show_alert=True)

# ========== USER REDEEM ==========
@R.callback_query(F.data == "user:redeem")
async def user_redeem_start(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.redeem_code)
    await cq.message.edit_text("🎁 Redeem Code\n\nApna redeem code enter karein:", reply_markup=make_kb([[premium_btn("Cancel", "user:home", "cross", "danger")]]), parse_mode="HTML")

# ========== USER REFER ==========
@R.callback_query(F.data == "user:refer")
async def user_refer(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    code = generate_user_refer_code(uid, d)
    save(d)
    ref_credits = d.get("settings", {}).get("ref_credits", 3)
    me = await cq.bot.get_me()
    await cq.message.edit_text(
        f"👥 Referral Program\n\nYour Code: <code>{code}</code>\n\nShare Link:\nhttps://t.me/{me.username}?start={code}\n\nHar referral pe {ref_credits} credits!",
        reply_markup=make_kb([[premium_btn("Back", "user:home", "back", "secondary")]]),
        parse_mode="HTML"
    )

# ========== USER STATS ==========
@R.callback_query(F.data == "user:stats")
async def user_stats(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    udata = d["users"].get(str(uid), {})
    stats = d.get("stats", {})
    is_premium_user = is_premium(uid, d)
    status_text = "👑 Premium" if is_premium_user else "Free"
    await cq.message.edit_text(
        f"📊 Your Stats\n\n"
        f"Status  : {status_text}\n"
        f"💰 Credits: {udata.get('credits', 0)}\n"
        f"📤 SMS Sent: {udata.get('uses', 0)}\n"
        f"📅 Joined: {fmt_time(udata.get('joined_at', 0))}\n\n"
        f"📈 Bot Total Sent: {stats.get('total_sent', 0)}",
        reply_markup=make_kb([[premium_btn("Back", "user:home", "back", "secondary")]]),
        parse_mode="HTML"
    )

# ========== USER SMS HISTORY ==========
@R.callback_query(F.data == "user:sms_history")
async def user_sms_history(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    history = d.get("sms_history", {}).get(str(uid), [])[-10:]
    if not history:
        text = "📜 Your SMS History\n\nAbhi tak koi SMS send nahi kiya."
    else:
        lines = ["📜 Your SMS History (Last 10)\n"]
        for i, entry in enumerate(reversed(history), 1):
            ts = fmt_time(entry.get("timestamp", 0))
            num = entry.get("number", "Unknown")
            msg_preview = entry.get("message", "")[:30]
            status_icon = "✅" if entry.get("status") == "sent" else "⏳"
            lines.append(f"{i}. [{ts}] {status_icon} <code>{mask_number(num)}</code> — {msg_preview}...")
        text = "\n".join(lines)
    await cq.message.edit_text(text, reply_markup=make_kb([[premium_btn("Back", "user:home", "back", "secondary")]]), parse_mode="HTML")

# ========== USER PRICING ==========
@R.callback_query(F.data == "user:pricing")
async def user_pricing(cq: CallbackQuery, state: FSMContext):
    d = load()
    plans = d.get("pricing", {}).get("plans", [])
    if not plans:
        await cq.answer("❌ No plans available!", show_alert=True)
        return
    text = "💰 Buy Credits\n\n"
    for plan in plans:
        text += f"📋 {plan['name']}\n   💰 Price: {plan['price']} {plan.get('currency', 'INR')}\n   🎁 Credits: {plan['credits']}\n\n"
    rows = []
    for plan in plans:
        rows.append([premium_btn(f"Buy {plan['name'][:20]}", f"plan:buy:{plan['id']}", "plan", "success")])
    rows.append([premium_btn("Back", "user:home", "back", "secondary")])
    await cq.message.edit_text(text, reply_markup=make_kb(rows), parse_mode="HTML")

# ========== USER INFO ==========
@R.callback_query(F.data == "user:info")
async def user_info(cq: CallbackQuery, state: FSMContext):
    await cq.message.edit_text(
        f"ℹ️ SMS Blast Bot {_VERSION}\n\n"
        f"Bot for sending bulk SMS via Firebase.\n\n"
        f"👤 Developer: <a href='{SUPER_ADMIN_LINK}'>{SUPER_ADMIN_NAME}</a>\n\n"
        f"📌 <b>Access System:</b>\n"
        f"• Free Mode: Open for all\n"
        f"• Premium Mode: Only approved users\n\n"
        f"Bot use karne ke liye credits ya premium chahiye.",
        reply_markup=make_kb([[premium_btn("Back", "user:home", "back", "secondary")]]),
        parse_mode="HTML",
        disable_web_page_preview=True
    )

# ========== BROADCAST ==========
@R.callback_query(F.data.in_({"owner:broadcast", "admin:broadcast"}))
async def panel_broadcast_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_admin(uid, d):
        await cq.answer("Admin Only!", show_alert=True)
        return
    await state.set_state(S.broadcast)
    back = "owner:home" if is_owner(uid, d) else "admin:home"
    await cq.message.edit_text("📢 Broadcast\n\nJo message broadcast karna hai woh type karein:", reply_markup=make_kb([[normal_btn("Cancel", back)]]), parse_mode="HTML")

@R.message(S.broadcast)
async def panel_broadcast_do(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_admin(uid, d):
        await state.clear()
        await msg.answer("Admin Only!", parse_mode="HTML")
        return
    broadcast_text = msg.text.strip()
    if msg.reply_to_message:
        replied = msg.reply_to_message
        if replied.text:
            broadcast_text = replied.text
            broadcast_entities = replied.entities
        else:
            await msg.answer("Reply to a message with text!", parse_mode="HTML")
            return
    else:
        broadcast_text = msg.text.split(maxsplit=1)[1] if len(msg.text.split(maxsplit=1)) > 1 else None
        if not broadcast_text:
            await msg.answer("Use: /broadcast [message]", parse_mode="HTML")
            return
    users = d.get("users", {})
    total = len(users)
    if total == 0:
        await msg.answer("No users found!", parse_mode="HTML")
        return
    await state.clear()
    progress_msg = await msg.answer(f"📢 Broadcast Started!\n\nTotal: {total}\nProgress: 0/{total}", parse_mode="HTML")
    success = 0
    fail = 0
    for idx, (uid_str, _) in enumerate(users.items(), 1):
        try:
            await msg.bot.send_message(int(uid_str), f"📢 Broadcast\n\n{broadcast_text}", parse_mode="HTML", disable_notification=True)
            success += 1
        except:
            fail += 1
        if idx % 20 == 0 or idx == total:
            try:
                await progress_msg.edit_text(f"📢 Broadcast in progress...\n\nTotal: {total}\nProgress: {idx}/{total}\n✅ Success: {success}\n❌ Failed: {fail}", parse_mode="HTML")
            except:
                pass
        await asyncio.sleep(0.03)
    await progress_msg.edit_text(f"✅ Broadcast Completed!\n\nTotal: {total}\n✅ Success: {success}\n❌ Failed: {fail}", parse_mode="HTML")
    log_activity(d, "broadcast", uid, f"Sent to {success} users")

@R.message(Command("broadcast"))
async def cmd_broadcast(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_admin(uid, d):
        await msg.answer("Admin Only!", parse_mode="HTML")
        return
    await state.set_state(S.broadcast)
    if msg.reply_to_message:
        await panel_broadcast_do(msg, state)
        return
    parts = msg.text.split(maxsplit=1)
    if len(parts) < 2:
        await msg.answer("📢 Broadcast System\n\nUse: /broadcast [message]", parse_mode="HTML")
        await state.clear()
        return
    await panel_broadcast_do(msg, state)

# ========== PRICING PLANS MENU ==========
@R.callback_query(F.data == "owner:pricing:menu")
async def owner_pricing_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    plans = d.get("pricing", {}).get("plans", [])
    text = f"💳 Pricing Plans\n\nTotal: {len(plans)}\n\n"
    for i, plan in enumerate(plans, 1):
        text += f"{i}. {plan['name']}\n   💰 {plan['price']} = {plan['credits']} credits\n   🔗 {plan['payment_link']}\n\n"
    rows = [[normal_btn("Add Plan", "owner:pricing:add")], [normal_btn("Remove Plan", "owner:pricing:remove")], [normal_btn("Back", "owner:home")]]
    await cq.message.edit_text(text, reply_markup=make_kb(rows), parse_mode="HTML")

# ========== ADD PLAN ==========
@R.callback_query(F.data == "owner:pricing:add")
async def owner_pricing_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.add_plan_name)
    await cq.message.edit_text("Add Plan\n\nStep 1/4: Plan name:", reply_markup=make_kb([[normal_btn("Cancel", "owner:pricing:menu")]]), parse_mode="HTML")

@R.message(S.add_plan_name)
async def owner_pricing_name(msg: Message, state: FSMContext):
    if not is_owner(msg.from_user.id, load()):
        await state.clear()
        return
    await state.update_data(plan_name=msg.text.strip())
    await state.set_state(S.add_plan_price)
    await msg.answer("Step 2/4: Price:", reply_markup=make_kb([[normal_btn("Cancel", "owner:pricing:menu")]]), parse_mode="HTML")

@R.message(S.add_plan_price)
async def owner_pricing_price(msg: Message, state: FSMContext):
    if not is_owner(msg.from_user.id, load()):
        await state.clear()
        return
    try:
        price = float(msg.text.strip())
        await state.update_data(plan_price=price)
    except:
        await msg.answer("❌ Valid price bhejo.", parse_mode="HTML")
        return
    await state.set_state(S.add_plan_credits)
    await msg.answer("Step 3/4: Credits:", reply_markup=make_kb([[normal_btn("Cancel", "owner:pricing:menu")]]), parse_mode="HTML")

@R.message(S.add_plan_credits)
async def owner_pricing_credits(msg: Message, state: FSMContext):
    if not is_owner(msg.from_user.id, load()):
        await state.clear()
        return
    try:
        credits = int(msg.text.strip())
        await state.update_data(plan_credits=credits)
    except:
        await msg.answer("❌ Valid number bhejo.", parse_mode="HTML")
        return
    await state.set_state(S.add_plan_link)
    await msg.answer("Step 4/4: Payment link:", reply_markup=make_kb([[normal_btn("Cancel", "owner:pricing:menu")]]), parse_mode="HTML")

@R.message(S.add_plan_link)
async def owner_pricing_link(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    link = msg.text.strip()
    if not link.startswith("http"):
        await msg.answer("❌ Valid URL bhejo.", parse_mode="HTML")
        return
    fsmd = await state.get_data()
    plan = {"id": str(int(time.time())), "name": fsmd.get("plan_name", "Plan"), "price": fsmd.get("plan_price", 0), "credits": fsmd.get("plan_credits", 0), "currency": "INR", "payment_link": link}
    d.setdefault("pricing", {}).setdefault("plans", []).append(plan)
    save(d)
    await state.clear()
    await msg.answer(f"✅ Plan Added!\n\n{plan['name']}\n💰 {plan['price']} INR = {plan['credits']} credits", reply_markup=make_kb([[normal_btn("Back", "owner:pricing:menu")]]), parse_mode="HTML")

# ========== REMOVE PLAN ==========
@R.callback_query(F.data == "owner:pricing:remove")
async def owner_pricing_remove(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    plans = d.get("pricing", {}).get("plans", [])
    if not plans:
        await cq.answer("No plans!", show_alert=True)
        return
    rows = []
    for plan in plans:
        rows.append([normal_btn(f"Remove {plan['name'][:25]}", f"owner:pricing:del:{plan['id']}")])
    rows.append([normal_btn("Back", "owner:pricing:menu")])
    await cq.message.edit_text("🗑 Remove Plan", reply_markup=make_kb(rows), parse_mode="HTML")

@R.callback_query(F.data.startswith("owner:pricing:del:"))
async def owner_pricing_del(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    plan_id = cq.data.split("owner:pricing:del:", 1)[1]
    d["pricing"]["plans"] = [p for p in d.get("pricing", {}).get("plans", []) if p["id"] != plan_id]
    save(d)
    await cq.answer("Removed!")
    await owner_pricing_menu(cq, state)

# ========== REDEEM MENU ==========
@R.callback_query(F.data == "owner:redeem:menu")
async def owner_redeem_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    codes = d.get("redeem_codes", {})
    text = f"🎁 Redeem Codes\n\nTotal: {len(codes)}\n\n"
    for code, data in list(codes.items())[:10]:
        status = "✅ Active" if data.get("uses_left", 0) != 0 else "❌ Expired"
        expiry_text = "Permanent"
        if data.get("expiry", 0) > 0:
            days_left = int((data.get("expiry", 0) - time.time()) // 86400)
            expiry_text = f"{days_left} days left"
        uses_text = "Unlimited" if data.get("uses_left", -1) == -1 else data.get("uses_left", 0)
        text += f"<code>{code}</code> — 💰{data['credits']} — {uses_text} uses — {expiry_text}\n"
    
    rows = [[normal_btn("Generate Code", "owner:redeem:gen")], [normal_btn("Delete Code", "owner:redeem:del")], [normal_btn("Back", "owner:home")]]
    await cq.message.edit_text(text, reply_markup=make_kb(rows), parse_mode="HTML")

# ========== DELETE REDEEM ==========
@R.callback_query(F.data == "owner:redeem:del")
async def owner_redeem_del_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    codes = d.get("redeem_codes", {})
    if not codes:
        await cq.answer("No codes!", show_alert=True)
        return
    rows = []
    for code in list(codes.keys())[:20]:
        rows.append([normal_btn(f"Delete {code}", f"owner:redeem:deldo:{code}")])
    rows.append([normal_btn("Back", "owner:redeem:menu")])
    await cq.message.edit_text("🗑 Delete Code", reply_markup=make_kb(rows), parse_mode="HTML")

@R.callback_query(F.data.startswith("owner:redeem:deldo:"))
async def owner_redeem_del_do(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    code = cq.data.split("owner:redeem:deldo:", 1)[1]
    if code in d.get("redeem_codes", {}):
        del d["redeem_codes"][code]
        save(d)
        await cq.answer("Deleted!")
    await owner_redeem_menu(cq, state)

# ========== ADD CREDITS ==========
@R.callback_query(F.data == "owner:credits:add")
async def owner_credits_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.add_credits_uid)
    await cq.message.edit_text("💰 Add Credits\n\nStep 1/2: User ID:", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.add_credits_uid)
async def owner_credits_add_uid(msg: Message, state: FSMContext):
    if not is_owner(msg.from_user.id, load()):
        await state.clear()
        return
    try:
        uid = int(msg.text.strip())
        await state.update_data(credit_uid=uid)
    except:
        await msg.answer("❌ Valid ID bhejo.", parse_mode="HTML")
        return
    await state.set_state(S.add_credits_amount)
    await msg.answer("Step 2/2: Amount:", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.add_credits_amount)
async def owner_credits_add_amount(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    try:
        amount = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid number bhejo.", parse_mode="HTML")
        return
    fsmd = await state.get_data()
    uid = fsmd.get("credit_uid")
    add_credits(uid, amount, d)
    save(d)
    await state.clear()
    try:
        await msg.bot.send_message(uid, f"💰 Credits Added!\n\n+{amount} credits!\nBalance: {get_user_credits(uid, d)}", parse_mode="HTML")
    except:
        pass
    await msg.answer(f"✅ {amount} credits added to <code>{uid}</code>!", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")

# ========== DEDUCT CREDITS ==========
@R.callback_query(F.data == "owner:credits:deduct")
async def owner_credits_deduct_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.deduct_credits_uid)
    await cq.message.edit_text("💰 Deduct Credits\n\nStep 1/2: User ID:", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.deduct_credits_uid)
async def owner_credits_deduct_uid(msg: Message, state: FSMContext):
    if not is_owner(msg.from_user.id, load()):
        await state.clear()
        return
    try:
        uid = int(msg.text.strip())
        await state.update_data(deduct_uid=uid)
    except:
        await msg.answer("❌ Valid ID bhejo.", parse_mode="HTML")
        return
    await state.set_state(S.deduct_credits_amount)
    await msg.answer("Step 2/2: Amount:", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.deduct_credits_amount)
async def owner_credits_deduct_amount(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    try:
        amount = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid number bhejo.", parse_mode="HTML")
        return
    fsmd = await state.get_data()
    uid = fsmd.get("deduct_uid")
    success = deduct_credits(uid, amount, d)
    save(d)
    await state.clear()
    if success:
        try:
            await msg.bot.send_message(uid, f"⚠️ Credits Deducted!\n\n-{amount} credits\nBalance: {get_user_credits(uid, d)}", parse_mode="HTML")
        except:
            pass
        await msg.answer(f"✅ {amount} credits deducted from <code>{uid}</code>!", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")
    else:
        await msg.answer(f"❌ Insufficient credits! User has {get_user_credits(uid, d)}", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")

# ========== ADD CREDITS ALL ==========
@R.callback_query(F.data == "owner:add_all_credits")
async def owner_add_all_credits_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.add_all_credits_amount)
    await cq.message.edit_text("💰 Add Credits to ALL Users\n\nKitne credits sabhi users ko dena hai?", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.add_all_credits_amount)
async def owner_add_all_credits_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    try:
        amount = int(msg.text.strip())
        if amount <= 0:
            raise ValueError
    except:
        await msg.answer("❌ Valid positive number bhejo.", parse_mode="HTML")
        return
    await state.clear()
    users = d.get("users", {})
    if not users:
        await msg.answer("❌ Koi user nahi hai!", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]))
        return
    count = 0
    for uid_str in users:
        add_credits(int(uid_str), amount, d)
        count += 1
    save(d)
    notification = f"💰 Credits Added!\n\nAapko {amount} credits mile hain!"
    success = 0
    for uid_str in users:
        try:
            await msg.bot.send_message(int(uid_str), notification, parse_mode="HTML")
            success += 1
            await asyncio.sleep(0.05)
        except:
            pass
    await msg.answer(f"✅ Credits Added!\n\n{amount} credits each\nTotal users: {count}\nNotified: {success}", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")
    log_activity(d, "add_credits_all", uid, f"Added {amount} to {count} users")

# ========== DEDUCT CREDITS ALL ==========
@R.callback_query(F.data == "owner:deduct_all_credits")
async def owner_deduct_all_credits_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.deduct_all_credits_amount)
    await cq.message.edit_text("💰 Deduct Credits from ALL Users\n\nKitne credits sabhi users se katne hain?\n\n⚠️ Owners/Admins se credits nahi katenge!", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.deduct_all_credits_amount)
async def owner_deduct_all_credits_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    try:
        amount = int(msg.text.strip())
        if amount <= 0:
            raise ValueError
    except:
        await msg.answer("❌ Valid positive number bhejo.", parse_mode="HTML")
        return
    await state.clear()
    users = d.get("users", {})
    if not users:
        await msg.answer("❌ Koi user nahi hai!", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]))
        return
    count = 0
    total_deducted = 0
    owners = d.get("owners", [MAIN_OWNER])
    admins = d.get("admins", [])
    for uid_str, udata in users.items():
        user_id = int(uid_str)
        if user_id in owners or user_id in admins:
            continue
        current = udata.get("credits", 0)
        if current >= amount:
            udata["credits"] = current - amount
            count += 1
            total_deducted += amount
        elif current > 0:
            udata["credits"] = 0
            count += 1
            total_deducted += current
    save(d)
    await msg.answer(f"✅ Credits Deducted!\n\n{amount} credits each\nTotal users affected: {count}\nTotal deducted: {total_deducted}\nOwners/Admins: Skipped", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")
    log_activity(d, "deduct_credits_all", uid, f"Deducted {total_deducted} from {count} users")

# ========== SETTINGS ==========
@R.callback_query(F.data == "owner:settings")
async def owner_settings(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    settings = d.get("settings", {})
    text = f"⚙️ Settings\n\nReferral Credits: {settings.get('ref_credits', 3)}\nMax Owners: {settings.get('max_owners', 6)}"
    rows = [[normal_btn("Set Referral Credits", "owner:settings:ref")], [normal_btn("Back", "owner:home")]]
    await cq.message.edit_text(text, reply_markup=make_kb(rows), parse_mode="HTML")

@R.callback_query(F.data == "owner:settings:ref")
async def owner_settings_ref(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.set_ref_credits)
    await cq.message.edit_text("Set Referral Credits\n\nReferral pe kitne credits dena hai?", reply_markup=make_kb([[normal_btn("Cancel", "owner:settings")]]), parse_mode="HTML")

@R.message(S.set_ref_credits)
async def owner_settings_ref_done(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    try:
        credits = int(msg.text.strip())
        if credits < 0:
            raise ValueError
    except:
        await msg.answer("❌ Valid positive number bhejo.", parse_mode="HTML")
        return
    d.setdefault("settings", {})["ref_credits"] = credits
    d["premium"]["ref_credits"] = credits
    save(d)
    await state.clear()
    await msg.answer(f"✅ Referral Credits Updated!\n\nAb har referral pe {credits} credits milenge.", reply_markup=make_kb([[normal_btn("Back", "owner:settings")]]), parse_mode="HTML")

# ========== ACTIVITY LOG ==========
@R.callback_query(F.data == "owner:activity")
async def owner_activity_log(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    log_entries = d.get("activity_log", [])[-20:]
    if not log_entries:
        text = "📜 Activity Log\n\nKoi activity nahi hai."
    else:
        lines = ["📜 Recent Activity\n"]
        for entry in reversed(log_entries):
            ts = fmt_time(entry.get("timestamp", 0))
            action = entry.get("action", "unknown")
            uid = entry.get("uid", 0)
            details = entry.get("details", "")
            lines.append(f"[{ts}] <code>{uid}</code> — {action} — {details}")
        text = "\n".join(lines)
    await cq.message.edit_text(text, reply_markup=make_kb([[normal_btn("Refresh", "owner:activity")], [normal_btn("Back", "owner:home")]]), parse_mode="HTML")

# ========== SMS HISTORY ==========
@R.callback_query(F.data == "owner:sms_history")
async def owner_sms_history(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    all_history = d.get("sms_history", {})
    total_entries = sum(len(v) for v in all_history.values())
    text = f"📋 Global SMS History\n\nTotal Records: {total_entries}\n\nPer-user history unke Stats mein available hai."
    await cq.message.edit_text(text, reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")

# ========== FORCE JOIN MENU ==========
@R.callback_query(F.data == "owner:fj:menu")
async def owner_fj_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    fj = d.get("force_join", {})
    channels = fj.get("channels", [])
    status = "ON" if fj.get("enabled") else "OFF"
    text = f"🔗 Force Join Settings\n\nStatus: {status}\nChannels: {len(channels)}\n\n"
    for ch in channels:
        req = "Required" if ch.get("required", True) else "Optional"
        text += f"• {ch.get('title', 'Channel')} (<code>{ch['id']}</code>)\n  {req} | {ch['link']}\n\n"
    rows = [[normal_btn("Add Channel", "owner:fj:add")], [normal_btn("Remove Channel", "owner:fj:remove")], [normal_btn("Enable" if not fj.get("enabled") else "Disable", "owner:fj:toggle")], [normal_btn("Back", "owner:home")]]
    await cq.message.edit_text(text, reply_markup=make_kb(rows), parse_mode="HTML")

# ========== FORCE JOIN ADD ==========
@R.callback_query(F.data == "owner:fj:add")
async def owner_fj_add_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await state.set_state(S.fj_add_channel)
    await cq.message.edit_text("Add Channel\n\nStep 1/2: Channel ID (e.g. -1001234567890):", reply_markup=make_kb([[normal_btn("Cancel", "owner:fj:menu")]]), parse_mode="HTML")

@R.message(S.fj_add_channel)
async def owner_fj_add_channel(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    try:
        ch_id = int(msg.text.strip())
    except:
        await msg.answer("❌ Valid channel ID bhejo.", parse_mode="HTML")
        return
    await state.update_data(fj_channel_id=ch_id)
    await state.set_state(S.fj_add_link)
    await msg.answer("Step 2/2: Invite link:", reply_markup=make_kb([[normal_btn("Cancel", "owner:fj:menu")]]), parse_mode="HTML")

@R.message(S.fj_add_link)
async def owner_fj_add_link(msg: Message, state: FSMContext):
    d = load()
    if not is_owner(msg.from_user.id, d):
        await state.clear()
        return
    link = msg.text.strip()
    if not link.startswith("http"):
        await msg.answer("❌ Valid link bhejo.", parse_mode="HTML")
        return
    fsmd = await state.get_data()
    ch_id = str(fsmd.get("fj_channel_id"))
    try:
        chat = await msg.bot.get_chat(int(ch_id))
        title = chat.title or "Channel"
    except:
        title = "Channel"
    channels = d.setdefault("force_join", {}).setdefault("channels", [])
    channels = [c for c in channels if str(c["id"]) != ch_id]
    channels.append({"id": ch_id, "link": link, "title": title, "required": True})
    d["force_join"]["channels"] = channels
    save(d)
    await state.clear()
    await msg.answer(f"✅ Channel Added!\n\n{title}\n{link}", reply_markup=make_kb([[normal_btn("Back", "owner:fj:menu")]]), parse_mode="HTML")

# ========== FORCE JOIN REMOVE ==========
@R.callback_query(F.data == "owner:fj:remove")
async def owner_fj_remove_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    channels = d.get("force_join", {}).get("channels", [])
    if not channels:
        await cq.answer("No channels!", show_alert=True)
        return
    rows = []
    for ch in channels:
        rows.append([normal_btn(f"Remove {ch.get('title', 'Channel')[:25]}", f"owner:fj:del:{ch['id']}")])
    rows.append([normal_btn("Back", "owner:fj:menu")])
    await cq.message.edit_text("🗑 Remove Channel", reply_markup=make_kb(rows), parse_mode="HTML")

@R.callback_query(F.data.startswith("owner:fj:del:"))
async def owner_fj_del(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    ch_id = cq.data.split("owner:fj:del:", 1)[1]
    d["force_join"]["channels"] = [c for c in d.get("force_join", {}).get("channels", []) if str(c["id"]) != ch_id]
    save(d)
    await cq.answer("Removed!")
    await owner_fj_menu(cq, state)

# ========== FORCE JOIN TOGGLE ==========
@R.callback_query(F.data == "owner:fj:toggle")
async def owner_fj_toggle(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    fj = d.setdefault("force_join", {})
    fj["enabled"] = not fj.get("enabled", False)
    save(d)
    status = "ENABLED" if fj["enabled"] else "DISABLED"
    await cq.answer(f"Force Join {status}!", show_alert=True)
    await owner_fj_menu(cq, state)

# ========== NUMBER PROTECTION ==========
@R.callback_query(F.data == "owner:protect")
async def owner_protect_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.set_state(S.protect_number)
    await cq.message.edit_text("🔒 Protect Number\n\nJis number ko protect karna hai woh enter karo:", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.protect_number)
async def owner_protect_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit() or len(number) < 7:
        await msg.answer("❌ Invalid number.", parse_mode="HTML")
        return
    PROTECTED_NUMBERS[number] = uid
    d["protected_numbers"] = PROTECTED_NUMBERS
    save(d)
    await state.clear()
    await msg.answer(f"🔒 Number Protected!\n\n<code>{number}</code>", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")
    log_activity(d, "number_protected", uid, f"Protected {number}")

# ========== PROTECTED LIST ==========
@R.callback_query(F.data == "owner:protected_list")
async def owner_protected_list(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d) and not is_admin(uid, d):
        await cq.answer("Access denied!", show_alert=True)
        return
    protected = d.get("protected_numbers", {})
    if not protected:
        await cq.message.edit_text("🔐 Protected Numbers List\n\nKoi number protected nahi hai.", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")
        return
    lines = ["🔐 Protected Numbers List\n\n"]
    is_owner_user = is_owner(uid, d) or is_main_owner(uid)
    for number, protector_uid in protected.items():
        display_number = number if is_owner_user else mask_number(number)
        protector_data = d.get("users", {}).get(str(protector_uid), {})
        protector_name = protector_data.get("name", "Unknown")
        lines.append(f"📞 <code>{display_number}</code>\n   🔒 Protected by: <code>{protector_uid}</code> ({protector_name})\n")
    rows = []
    if is_owner_user:
        rows.append([normal_btn("Remove Protection", "owner:protected_remove")])
    rows.append([normal_btn("Back", "owner:home")])
    await cq.message.edit_text("\n".join(lines), reply_markup=make_kb(rows), parse_mode="HTML")

# ========== REMOVE PROTECTION ==========
@R.callback_query(F.data == "owner:protected_remove")
async def owner_protected_remove_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d) and not is_main_owner(uid):
        await cq.answer("Owner only!", show_alert=True)
        return
    protected = d.get("protected_numbers", {})
    if not protected:
        await cq.answer("No protected numbers!", show_alert=True)
        return
    rows = []
    for number in protected:
        rows.append([normal_btn(f"Remove {number}", f"owner:protected_del:{number}")])
    rows.append([normal_btn("Back", "owner:protected_list")])
    await cq.message.edit_text("🗑 Remove Protected Number", reply_markup=make_kb(rows), parse_mode="HTML")

@R.callback_query(F.data.startswith("owner:protected_del:"))
async def owner_protected_del(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not is_owner(uid, d) and not is_main_owner(uid):
        await cq.answer("Owner only!", show_alert=True)
        return
    number = cq.data.split("owner:protected_del:", 1)[1]
    if number in d.get("protected_numbers", {}):
        del d["protected_numbers"][number]
        save(d)
        global PROTECTED_NUMBERS
        PROTECTED_NUMBERS = d["protected_numbers"]
        await cq.answer(f"✅ Protection removed for {number}!", show_alert=True)
    await owner_protected_list(cq, state)

# ========== TRACK NUMBER ==========
@R.callback_query(F.data == "owner:track")
async def owner_track_start(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("Owner only!", show_alert=True)
        return
    await state.set_state(S.track_number)
    await cq.message.edit_text("📊 Number Tracker\n\nJis number ki tracking karni hai woh enter karo:", reply_markup=make_kb([[normal_btn("Cancel", "owner:home")]]), parse_mode="HTML")

@R.message(S.track_number)
async def owner_track_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    if not is_owner(uid, d):
        await state.clear()
        return
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit() or len(number) < 7:
        await msg.answer("❌ Invalid number.", parse_mode="HTML")
        return
    await state.clear()
    all_history = d.get("sms_history", {})
    users_who_sent = []
    for uid_str, history_list in all_history.items():
        for entry in history_list:
            if entry.get("number") == number:
                user_data = d.get("users", {}).get(uid_str, {})
                users_who_sent.append({"uid": int(uid_str), "name": user_data.get("name", "Unknown"), "timestamp": entry.get("timestamp", 0)})
                break
    if not users_who_sent:
        await msg.answer(f"📊 Number Tracker\n\n<code>{number}</code>\n\nIs number pe kisi ne SMS nahi bheja.", reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")
        return
    lines = [f"📊 Number Tracker\n\n<code>{number}</code>\n\nUsers who sent to this number:\n"]
    for entry in users_who_sent:
        ts = fmt_time(entry["timestamp"])
        lines.append(f"• <code>{entry['uid']}</code> — {entry['name'][:20]} — {ts}")
    await msg.answer("\n".join(lines), reply_markup=make_kb([[normal_btn("Back", "owner:home")]]), parse_mode="HTML")

# ========== EXPORT SCRIPT ==========
@R.callback_query(F.data == "owner:export_script")
async def owner_export_script(cq: CallbackQuery, state: FSMContext):
    d = load()
    if not is_owner(cq.from_user.id, d):
        await cq.answer("", show_alert=True)
        return
    await cq.answer("Exporting...")
    try:
        script_path = os.path.abspath(__file__)
        if not os.path.exists(script_path):
            script_path = _DATA_FILE.replace(".json", ".py")
        await cq.message.reply_document(document=FSInputFile(script_path), caption=f"📤 Script Export — {_VERSION}", parse_mode="HTML")
    except Exception as e:
        await cq.answer(f"Export failed: {str(e)[:40]}", show_alert=True)

# ========== MAIN ==========
async def main():
    bot = Bot(token=BOT_TOKEN)
    dp = Dispatcher(storage=MemoryStorage())
    dp.include_router(R)
    me = await bot.get_me()
    log.info(f"✅ @{me.username} — SMS Blast Bot {_VERSION} started!")
    scanner_task = asyncio.create_task(background_firebase_scanner(bot))
    log.info("🔄 Background scanner task created")
    try:
        await bot.send_message(MAIN_OWNER, f"🚀 SMS Blast Bot {_VERSION} Online!\n@{me.username}", parse_mode="HTML")
    except Exception as e:
        log.warning(f"Owner notify: {e}")
    await dp.start_polling(bot, allowed_updates=dp.resolve_used_update_types())

if __name__ == "__main__":
    asyncio.run(main())
