import asyncio
import json
import os
import time
import logging
import random
import string
import threading
from datetime import datetime

import aiohttp
from aiogram import Bot, Dispatcher, F, Router
from aiogram.types import (
    Message, CallbackQuery,
    InlineKeyboardMarkup, InlineKeyboardButton,
    FSInputFile, BufferedInputFile
)
from aiogram.filters import Command, CommandStart
from aiogram.fsm.context import FSMContext
from aiogram.fsm.state import State, StatesGroup
from aiogram.fsm.storage.memory import MemoryStorage
from aiogram.exceptions import TelegramBadRequest

# =================================================
# CONFIG
# =================================================

BOT_TOKEN = "8434134360:AAEQ3CWPUK_FgIGlrxiw-bxVijtOZnbGV6c"
MAIN_OWNER = 7651030474
_DATA_FILE = "powerbot.json"

SPEED_FAST = 0.05
SPEED_MEDIUM = 0.2
SPEED_SLOW = 0.5
SPEED_DEFAULT = SPEED_MEDIUM

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
log = logging.getLogger("PowerBot")

_DB_LOCK = threading.Lock()
USER_SESSIONS = {}
SESSIONS_LOCK = asyncio.Lock()
CACHED_DEVICES = []
FB_DEVICE_COUNTS = {}
SCANNING_IN_PROGRESS = False
SCAN_LOCK = asyncio.Lock()
PROTECTED_NUMBERS = {}

# =================================================
# EMOJIS
# =================================================

FIRE = "🔥"
STAR = "⭐"
ROCKET = "🚀"
CROWN = "👑"
SHIELD = "🛡"
MONEY = "💰"
PHONE = "📱"
CHECK = "✅"
CROSS = "❌"
WARNING = "⚠️"
LOCK = "🔒"
GIFT = "🎁"
BELL = "🔔"
GEAR = "⚙️"
VIDEO = "📹"

# =================================================
# DATA FUNCTIONS
# =================================================

def default_data():
    return {
        "owners": [MAIN_OWNER],
        "admins": [],
        "banned": [],
        "free_mode": False,
        "approved": [],
        "firebases": [],
        "users": {},
        "stats": {"total_sent": 0, "total_failed": 0},
        "force_join": {"enabled": False, "channels": []},
        "redeem_codes": {},
        "settings": {"ref_credits": 3},
        "protected_numbers": {},
        "videos": []
    }

def load():
    with _DB_LOCK:
        if os.path.exists(_DATA_FILE):
            try:
                with open(_DATA_FILE, "r") as f:
                    data = json.load(f)
                default = default_data()
                for k, v in default.items():
                    if k not in data:
                        data[k] = v
                if MAIN_OWNER not in data.get("owners", []):
                    data["owners"].insert(0, MAIN_OWNER)
                global PROTECTED_NUMBERS
                PROTECTED_NUMBERS = data.get("protected_numbers", {})
                return data
            except Exception as e:
                log.error(f"Load error: {e}")
        d = default_data()
        save(d)
        return d

def save(d):
    with _DB_LOCK:
        d["protected_numbers"] = PROTECTED_NUMBERS
        with open(_DATA_FILE, "w") as f:
            json.dump(d, f, indent=2)

def reg_user(uid, name, d):
    k = str(uid)
    if k not in d["users"]:
        d["users"][k] = {
            "name": name, "uses": 0, "credits": 0,
            "joined_at": int(time.time()),
            "refer_code": None, "referred_by": None
        }
        return True
    return False

def is_owner(uid, d):
    return uid in d.get("owners", [MAIN_OWNER]) or uid == MAIN_OWNER

def is_admin(uid, d):
    return is_owner(uid, d) or uid in d.get("admins", [])

def is_banned(uid, d):
    return uid in d.get("banned", [])

def can_use(uid, d):
    if is_banned(uid, d): return False
    if is_admin(uid, d): return True
    if d.get("free_mode"): return True
    if uid in d.get("approved", []): return True
    return False

def get_user_credits(uid, d):
    return d.get("users", {}).get(str(uid), {}).get("credits", 0)

def add_credits(uid, amount, d, is_manual=False):
    k = str(uid)
    if k not in d.get("users", {}):
        d["users"][k] = {"credits": 0}
    d["users"][k]["credits"] = d["users"][k].get("credits", 0) + amount

def deduct_credits(uid, amount, d):
    k = str(uid)
    if k in d.get("users", {}):
        current = d["users"][k].get("credits", 0)
        if current >= amount:
            d["users"][k]["credits"] = current - amount
            return True
    return False

def generate_refer_code(uid, d):
    k = str(uid)
    if k in d.get("users", {}) and d["users"][k].get("refer_code"):
        return d["users"][k]["refer_code"]
    while True:
        code = "REF" + "".join(random.choices(string.ascii_uppercase + string.digits, k=8))
        exists = any(u.get("refer_code") == code for u in d.get("users", {}).values())
        if not exists:
            break
    d["users"][k]["refer_code"] = code
    return code

def fmt_time(ts):
    return datetime.fromtimestamp(ts).strftime("%d/%m/%Y %H:%M")

# =================================================
# STATES
# =================================================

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
    add_firebase_file = State()
    add_owner = State()
    add_admin = State()
    ban_user = State()
    unban_user = State()
    broadcast = State()
    fj_add_channel = State()
    fj_add_link = State()
    add_credits_uid = State()
    add_credits_amount = State()
    deduct_credits_uid = State()
    deduct_credits_amount = State()
    gen_redeem_credits = State()
    gen_redeem_uses = State()
    protect_number = State()
    add_video = State()

# =================================================
# KEYBOARDS
# =================================================

def user_kb():
    return InlineKeyboardMarkup(inline_keyboard=[
        [InlineKeyboardButton(text="📤 Send SMS", callback_data="user:send")],
        [InlineKeyboardButton(text="📹 Videos", callback_data="user:video")],
        [InlineKeyboardButton(text="💰 Credits", callback_data="user:credits")],
        [InlineKeyboardButton(text="🎁 Redeem", callback_data="user:redeem")],
        [InlineKeyboardButton(text="👥 Refer", callback_data="user:refer")],
        [InlineKeyboardButton(text="📜 History", callback_data="user:history")]
    ])

def owner_kb(d):
    return InlineKeyboardMarkup(inline_keyboard=[
        [InlineKeyboardButton(text="📤 Send SMS", callback_data="owner:send")],
        [InlineKeyboardButton(text="🔥 Firebase Add/Remove", callback_data="owner:fb:menu:0")],
        [InlineKeyboardButton(text="📹 Videos", callback_data="owner:videos:menu")],
        [InlineKeyboardButton(text="👑 Super Admins", callback_data="owner:owners:menu")],
        [InlineKeyboardButton(text="🛡 Admins", callback_data="owner:admins:menu")],
        [InlineKeyboardButton(text="👥 Users", callback_data="owner:users:list")],
        [InlineKeyboardButton(text="🚫 Ban/Unban", callback_data="owner:ban")],
        [InlineKeyboardButton(text="📢 Broadcast", callback_data="owner:broadcast")],
        [InlineKeyboardButton(text="💰 Credits", callback_data="owner:credits:add")],
        [InlineKeyboardButton(text="🎁 Redeem Codes", callback_data="owner:redeem:menu")],
        [InlineKeyboardButton(text="🔗 Force Join", callback_data="owner:fj:menu")],
        [InlineKeyboardButton(text="🔒 Protect Number", callback_data="owner:protect")],
        [InlineKeyboardButton(text="📤 Export Logs", callback_data="owner:logs")],
        [InlineKeyboardButton(text="🔄 Refresh", callback_data="owner:refresh")]
    ])

def admin_kb(d):
    return InlineKeyboardMarkup(inline_keyboard=[
        [InlineKeyboardButton(text="📤 Send SMS", callback_data="admin:send")],
        [InlineKeyboardButton(text="📹 Videos", callback_data="owner:videos:menu")],
        [InlineKeyboardButton(text="👥 Users", callback_data="admin:users:list")],
        [InlineKeyboardButton(text="🚫 Ban/Unban", callback_data="admin:ban")],
        [InlineKeyboardButton(text="📢 Broadcast", callback_data="admin:broadcast")],
        [InlineKeyboardButton(text="🔄 Refresh", callback_data="admin:refresh")]
    ])

def speed_kb(prefix):
    return InlineKeyboardMarkup(inline_keyboard=[
        [InlineKeyboardButton(text="🚀 Fast", callback_data=f"{prefix}:speed:fast"),
         InlineKeyboardButton(text="⚡ Medium", callback_data=f"{prefix}:speed:medium"),
         InlineKeyboardButton(text="🐢 Slow", callback_data=f"{prefix}:speed:slow")],
        [InlineKeyboardButton(text="❌ Cancel", callback_data=f"{prefix}:home")]
    ])

def back_btn(callback):
    return InlineKeyboardMarkup(inline_keyboard=[
        [InlineKeyboardButton(text="🔙 Back", callback_data=callback)]
    ])

def fb_menu_kb(d, page=0):
    fbs = d.get("firebases", [])
    per_page = 8
    total_pages = max(1, (len(fbs) + per_page - 1) // per_page)
    page = max(0, min(page, total_pages - 1))
    
    start = page * per_page
    current = fbs[start:start + per_page]

    rows = [
        [InlineKeyboardButton(text="➕ Add Single", callback_data="owner:fb:add"),
         InlineKeyboardButton(text="📄 Add TXT", callback_data="owner:fb:add_file")]
    ]
    for fb in current:
        label = fb.get("label", fb["url"].replace("https://", "")[:20])
        rows.append([
            InlineKeyboardButton(text=f"{FIRE} {label}", callback_data="noop"),
            InlineKeyboardButton(text="🗑 Remove", callback_data=f"owner:fb:del:{fb['id']}:{page}")
        ])
    
    nav = []
    if page > 0:
        nav.append(InlineKeyboardButton(text="◀️ Prev", callback_data=f"owner:fb:menu:{page-1}"))
    if page < total_pages - 1:
        nav.append(InlineKeyboardButton(text="Next ▶️", callback_data=f"owner:fb:menu:{page+1}"))
    if nav:
        rows.append(nav)
    
    rows.append([InlineKeyboardButton(text="🔙 Back", callback_data="owner:home")])
    return InlineKeyboardMarkup(inline_keyboard=rows)

# =================================================
# FIREBASE FUNCTIONS
# =================================================

def normalize_url(url):
    url = url.strip()
    if url.endswith('/'):
        url = url[:-1]
    return url

async def get_all_online_devices(d):
    fbs = d.get("firebases", [])
    if not fbs:
        return []
    
    results = []
    async def fetch_fb(fb):
        try:
            url = fb["url"].rstrip("/") + "/clients.json?shallow=true"
            async with aiohttp.ClientSession() as s:
                async with s.get(url, timeout=10) as r:
                    if r.status != 200:
                        return
                    data = await r.json()
                    if not data:
                        return
                    for dev_id in data.keys():
                        dev_url = fb["url"].rstrip("/") + f"/clients/{dev_id}.json"
                        try:
                            async with s.get(dev_url, timeout=8) as r2:
                                if r2.status == 200:
                                    dev_data = await r2.json()
                                    if dev_data and (
                                        dev_data.get("online") or 
                                        dev_data.get("isOnline") or 
                                        dev_data.get("status") == "online"
                                    ):
                                        results.append({
                                            "fb_id": fb["id"],
                                            "fb_url": fb["url"],
                                            "fb_label": fb.get("label", fb["url"][:30]),
                                            "dev_id": dev_id,
                                            "dev_name": dev_data.get("deviceName", dev_id[:16]),
                                            "sims": dev_data.get("sims", [{"simSlotIndex": 0}])
                                        })
                        except:
                            pass
        except:
            pass
    
    await asyncio.gather(*[fetch_fb(fb) for fb in fbs])
    return results

async def send_sms_via_device(fb_url, dev_id, sim_slot, to, message):
    try:
        url = fb_url.rstrip("/") + f"/clients/{dev_id}/webhookEvent/sendSms.json"
        payload = {
            "from": sim_slot,
            "to": to.strip(),
            "message": message.strip(),
            "isSended": False,
            "timestamp": int(time.time())
        }
        async with aiohttp.ClientSession() as s:
            async with s.put(url, json=payload, timeout=6) as r:
                return r.status < 300
    except:
        return False

# =================================================
# SMS BLAST ENGINE
# =================================================

class UserSession:
    def __init__(self, uid):
        self.uid = uid
        self.cancelled = False
        self.sent = 0
        self.failed = 0
        self.task = None
        self.start_time = time.time()
        self.lock = asyncio.Lock()
        self.number = None

async def run_sms_blast(bot, msg, uid, number, message, count, devices, speed):
    async with SESSIONS_LOCK:
        if uid in USER_SESSIONS:
            old = USER_SESSIONS[uid]
            if old.task and not old.task.done():
                await msg.answer(f"{WARNING} Already sending! Wait or stop.")
                return
        session = UserSession(uid)
        session.number = number
        USER_SESSIONS[uid] = session
    
    d = load()
    is_user = not is_admin(uid, d)
    
    if is_user:
        credits = get_user_credits(uid, d)
        if credits <= 0:
            await msg.answer(f"{CROSS} No credits! Use /start to check.")
            return
        if count > credits:
            count = credits
    
    progress = await msg.answer(f"{ROCKET} Sending to {len(devices)} devices...\nSpeed: {'Fast' if speed==SPEED_FAST else 'Medium' if speed==SPEED_MEDIUM else 'Slow'}")
    
    sent = 0
    failed = 0
    left = count
    
    for device in devices:
        if left <= 0 or session.cancelled:
            break
        
        sims = device.get("sims", [{"simSlotIndex": 0}])
        for sim in sims:
            if left <= 0 or session.cancelled:
                break
            
            ok = await send_sms_via_device(
                device["fb_url"],
                device["dev_id"],
                sim.get("simSlotIndex", 0),
                number,
                message
            )
            
            if ok:
                sent += 1
                if is_user:
                    deduct_credits(uid, 1, d)
            else:
                failed += 1
            left -= 1
            
            if (sent + failed) % 5 == 0 or left == 0:
                try:
                    await progress.edit_text(
                        f"{ROCKET} Sending...\n"
                        f"✅ Sent: {sent}\n"
                        f"❌ Failed: {failed}\n"
                        f"📊 Left: {left}\n"
                        f"{'🛑' if session.cancelled else '⏳'} {('Stopping...' if session.cancelled else 'In progress')}"
                    )
                except:
                    pass
            
            await asyncio.sleep(speed)
    
    session.sent = sent
    session.failed = failed
    
    # Update user stats
    k = str(uid)
    if k in d["users"]:
        d["users"][k]["uses"] = d["users"][k].get("uses", 0) + sent
    d["stats"]["total_sent"] = d["stats"].get("total_sent", 0) + sent
    d["stats"]["total_failed"] = d["stats"].get("total_failed", 0) + failed
    save(d)
    
    async with SESSIONS_LOCK:
        if uid in USER_SESSIONS:
            del USER_SESSIONS[uid]
    
    await progress.edit_text(
        f"{CHECK if sent > 0 else CROSS} SMS Blast Complete!\n"
        f"📱 To: {number}\n"
        f"✅ Sent: {sent}\n"
        f"❌ Failed: {failed}\n"
        f"⏱️ Time: {int(time.time() - session.start_time)}s\n"
        f"{'🛑 Stopped by user' if session.cancelled else '✅ Done'}"
    )

# =================================================
# BOT HANDLERS
# =================================================

router = Router()

@router.message(CommandStart())
async def start_cmd(msg: Message, state: FSMContext):
    await state.clear()
    uid = msg.from_user.id
    name = msg.from_user.full_name or "User"
    d = load()
    reg_user(uid, name, d)
    save(d)
    
    if is_banned(uid, d):
        await msg.answer(f"{CROSS} You are banned!")
        return
    
    if is_owner(uid, d):
        await msg.answer(f"{CROWN} Owner Panel\n\n{BOT_TOKEN[:20]}...", reply_markup=owner_kb(d))
    elif is_admin(uid, d):
        await msg.answer(f"{SHIELD} Admin Panel", reply_markup=admin_kb(d))
    else:
        await msg.answer(
            f"{PHONE} SMS Blast Bot\n\n"
            f"👤 {name}\n"
            f"💰 Credits: {get_user_credits(uid, d)}\n"
            f"📤 Sent: {d['users'].get(str(uid), {}).get('uses', 0)}\n\n"
            f"Use buttons below!",
            reply_markup=user_kb()
        )

@router.message(Command("logs"))
async def logs_cmd(msg: Message):
    uid = msg.from_user.id
    d = load()
    if not is_owner(uid, d):
        return
    
    log_text = f"=== POWER BOT LOGS ===\n\n"
    log_text += f"Users: {len(d['users'])}\n"
    log_text += f"Firebases: {len(d['firebases'])}\n"
    log_text += f"Owners: {d['owners']}\n"
    log_text += f"Admins: {d['admins']}\n"
    log_text += f"Banned: {d['banned']}\n"
    log_text += f"Total Sent: {d['stats']['total_sent']}\n\n"
    log_text += f"--- Devices ---\n"
    for dev in CACHED_DEVICES[:20]:
        log_text += f"{dev['dev_name']} | {dev['fb_label']}\n"
    log_text += f"\n--- Protected Numbers ---\n"
    for num, p in d.get("protected_numbers", {}).items():
        log_text += f"{num} | {p}\n"
    
    file = BufferedInputFile(log_text.encode(), filename=f"logs_{int(time.time())}.txt")
    await msg.answer_document(file, caption="📜 Full Logs")

# =================================================
# CALLBACK HANDLERS
# =================================================

@router.callback_query(F.data == "owner:home")
async def owner_home(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    await cq.message.edit_text(f"{CROWN} Owner Panel", reply_markup=owner_kb(d))

@router.callback_query(F.data == "admin:home")
async def admin_home(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    await cq.message.edit_text(f"{SHIELD} Admin Panel", reply_markup=admin_kb(d))

@router.callback_query(F.data == "user:home")
async def user_home(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    uid = cq.from_user.id
    await cq.message.edit_text(
        f"{PHONE} SMS Blast Bot\n\n"
        f"💰 Credits: {get_user_credits(uid, d)}\n"
        f"📤 Sent: {d['users'].get(str(uid), {}).get('uses', 0)}",
        reply_markup=user_kb()
    )

@router.callback_query(F.data == "owner:refresh")
async def owner_refresh(cq: CallbackQuery):
    d = load()
    await cq.message.edit_text(f"{CROWN} Owner Panel", reply_markup=owner_kb(d))
    await cq.answer("✅ Refreshed!")

@router.callback_query(F.data == "admin:refresh")
async def admin_refresh(cq: CallbackQuery):
    d = load()
    await cq.message.edit_text(f"{SHIELD} Admin Panel", reply_markup=admin_kb(d))
    await cq.answer("✅ Refreshed!")

# =================================================
# FIREBASE MANAGEMENT
# =================================================

@router.callback_query(F.data.startswith("owner:fb:menu"))
async def fb_menu(cq: CallbackQuery, state: FSMContext):
    await state.clear()
    d = load()
    parts = cq.data.split(":")
    page = int(parts[3]) if len(parts) > 3 else 0
    await cq.message.edit_text(
        f"{FIRE} Firebase Manager\n\nTotal: {len(d['firebases'])}",
        reply_markup=fb_menu_kb(d, page)
    )

@router.callback_query(F.data == "owner:fb:add")
async def fb_add_start(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.add_firebase)
    await cq.message.edit_text(
        f"{FIRE} Add Firebase\n\nSend URL:\nFormat: Label | https://project.firebaseio.com",
        reply_markup=back_btn("owner:fb:menu:0")
    )

@router.message(S.add_firebase)
async def fb_add_done(msg: Message, state: FSMContext):
    d = load()
    text = msg.text.strip()
    if "|" in text:
        parts = text.split("|", 1)
        label = parts[0].strip()
        url = parts[1].strip()
    else:
        url = text
        label = url.replace("https://", "").split(".")[0][:20]
    
    url = normalize_url(url)
    if not url.startswith("http"):
        await msg.answer(f"{CROSS} Invalid URL!")
        return
    
    fbs = d.get("firebases", [])
    if any(fb["url"] == url for fb in fbs):
        await msg.answer(f"{WARNING} Already added!")
        await state.clear()
        return
    
    fbs.append({
        "id": str(int(time.time())),
        "url": url,
        "label": label,
        "added_at": int(time.time())
    })
    d["firebases"] = fbs
    save(d)
    await state.clear()
    await msg.answer(f"{CHECK} Added!\n{label}\n{url}", reply_markup=fb_menu_kb(load()))

@router.callback_query(F.data == "owner:fb:add_file")
async def fb_add_file_start(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.add_firebase_file)
    await cq.message.edit_text(
        f"{FIRE} Bulk Add Firebase\n\nSend a .txt file with URLs\n\nFormat:\n1 | https://project.firebaseio.com\n2 | https://project2.firebaseio.com",
        reply_markup=back_btn("owner:fb:menu:0")
    )

@router.message(S.add_firebase_file, F.document)
async def fb_add_file_done(msg: Message, state: FSMContext):
    d = load()
    doc = msg.document
    if not doc.file_name.endswith('.txt'):
        await msg.answer(f"{CROSS} Send .txt file only!")
        return
    
    file = await msg.bot.get_file(doc.file_id)
    content = await msg.bot.download_file(file.file_path)
    text = content.decode('utf-8', errors='ignore')
    
    fbs = d.get("firebases", [])
    existing = {fb["url"] for fb in fbs}
    added = 0
    
    for line in text.splitlines():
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
        
        url = normalize_url(url)
        if not url.startswith("http") or url in existing:
            continue
        
        existing.add(url)
        fbs.append({
            "id": str(int(time.time() * 1000) + random.randint(100, 999)),
            "url": url,
            "label": label,
            "added_at": int(time.time())
        })
        added += 1
    
    d["firebases"] = fbs
    save(d)
    await state.clear()
    await msg.answer(f"{CHECK} Added {added} Firebase(s)!", reply_markup=fb_menu_kb(load()))

@router.callback_query(F.data.startswith("owner:fb:del:"))
async def fb_del(cq: CallbackQuery):
    d = load()
    parts = cq.data.split(":")
    fb_id = parts[3]
    page = int(parts[4]) if len(parts) > 4 else 0
    
    d["firebases"] = [fb for fb in d["firebases"] if fb["id"] != fb_id]
    save(d)
    await cq.answer("🗑 Removed!")
    await cq.message.edit_text(
        f"{FIRE} Firebase Manager\n\nTotal: {len(d['firebases'])}",
        reply_markup=fb_menu_kb(d, page)
    )

# =================================================
# SEND SMS - USER
# =================================================

@router.callback_query(F.data == "user:send")
async def user_send(cq: CallbackQuery, state: FSMContext):
    d = load()
    uid = cq.from_user.id
    if not can_use(uid, d):
        await cq.answer("❌ No access!", True)
        return
    
    credits = get_user_credits(uid, d)
    if credits <= 0:
        await cq.answer("❌ No credits!", True)
        return
    
    await state.set_state(S.send_number)
    await cq.message.edit_text(
        f"{PHONE} Send SMS\n\nEnter number:\nExample: +919876543210",
        reply_markup=back_btn("user:home")
    )

@router.message(S.send_number)
async def user_got_number(msg: Message, state: FSMContext):
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit() or len(number) < 7:
        await msg.answer(f"{CROSS} Invalid number!")
        return
    
    if number in PROTECTED_NUMBERS:
        await msg.answer(f"{LOCK} This number is protected!")
        return
    
    await state.update_data(number=number)
    await state.set_state(S.send_message)
    await msg.answer(f"{PHONE} Number: {number}\n\nSend your message:")

@router.message(S.send_message)
async def user_got_message(msg: Message, state: FSMContext):
    await state.update_data(message=msg.text.strip())
    await state.set_state(S.send_speed)
    await msg.answer("Select speed:", reply_markup=speed_kb("user"))

@router.callback_query(F.data.in_({"user:speed:fast", "user:speed:medium", "user:speed:slow"}))
async def user_speed(cq: CallbackQuery, state: FSMContext):
    speed_map = {
        "user:speed:fast": SPEED_FAST,
        "user:speed:medium": SPEED_MEDIUM,
        "user:speed:slow": SPEED_SLOW
    }
    speed = speed_map.get(cq.data, SPEED_MEDIUM)
    await state.update_data(speed=speed)
    await state.set_state(S.send_count)
    await cq.message.edit_text("How many SMS to send?", reply_markup=back_btn("user:home"))

@router.message(S.send_count)
async def user_got_count(msg: Message, state: FSMContext):
    try:
        count = int(msg.text.strip())
        if count < 1:
            raise ValueError
    except:
        await msg.answer(f"{CROSS} Send a number!")
        return
    
    data = await state.get_data()
    number = data.get("number")
    message = data.get("message")
    speed = data.get("speed", SPEED_MEDIUM)
    
    d = load()
    uid = msg.from_user.id
    credits = get_user_credits(uid, d)
    if count > credits:
        count = credits
    
    devices = await get_all_online_devices(d)
    if not devices:
        await msg.answer(f"{CROSS} No online devices!")
        return
    
    await state.clear()
    await run_sms_blast(msg.bot, msg, uid, number, message, count, devices, speed)

# =================================================
# OWNER/ADMIN SEND SMS
# =================================================

@router.callback_query(F.data == "owner:send")
async def owner_send(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.owner_send_number)
    await cq.message.edit_text(f"{CROWN} Send SMS\n\nEnter number:", reply_markup=back_btn("owner:home"))

@router.message(S.owner_send_number)
async def owner_got_number(msg: Message, state: FSMContext):
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit():
        await msg.answer(f"{CROSS} Invalid number!")
        return
    await state.update_data(number=number)
    await state.set_state(S.owner_send_message)
    await msg.answer(f"Number: {number}\n\nSend message:")

@router.message(S.owner_send_message)
async def owner_got_message(msg: Message, state: FSMContext):
    await state.update_data(message=msg.text.strip())
    await state.set_state(S.owner_send_speed)
    await msg.answer("Select speed:", reply_markup=speed_kb("owner"))

@router.callback_query(F.data.in_({"owner:speed:fast", "owner:speed:medium", "owner:speed:slow"}))
async def owner_speed(cq: CallbackQuery, state: FSMContext):
    speed_map = {"owner:speed:fast": SPEED_FAST, "owner:speed:medium": SPEED_MEDIUM, "owner:speed:slow": SPEED_SLOW}
    speed = speed_map.get(cq.data, SPEED_MEDIUM)
    await state.update_data(speed=speed)
    await state.set_state(S.owner_send_count)
    await cq.message.edit_text("How many SMS?")

@router.message(S.owner_send_count)
async def owner_got_count(msg: Message, state: FSMContext):
    try:
        count = int(msg.text.strip())
    except:
        await msg.answer("Send number!")
        return
    
    data = await state.get_data()
    d = load()
    devices = await get_all_online_devices(d)
    if not devices:
        await msg.answer("No online devices!")
        return
    
    await state.clear()
    await run_sms_blast(msg.bot, msg, msg.from_user.id, data["number"], data["message"], count, devices, data.get("speed", SPEED_MEDIUM))

# =================================================
# ADMIN SEND
# =================================================

@router.callback_query(F.data == "admin:send")
async def admin_send(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.admin_send_number)
    await cq.message.edit_text(f"{SHIELD} Send SMS\n\nEnter number:", reply_markup=back_btn("admin:home"))

@router.message(S.admin_send_number)
async def admin_got_number(msg: Message, state: FSMContext):
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit():
        await msg.answer(f"{CROSS} Invalid!")
        return
    await state.update_data(number=number)
    await state.set_state(S.admin_send_message)
    await msg.answer(f"Number: {number}\n\nMessage:")

@router.message(S.admin_send_message)
async def admin_got_message(msg: Message, state: FSMContext):
    await state.update_data(message=msg.text.strip())
    await state.set_state(S.admin_send_speed)
    await msg.answer("Speed:", reply_markup=speed_kb("admin"))

@router.callback_query(F.data.in_({"admin:speed:fast", "admin:speed:medium", "admin:speed:slow"}))
async def admin_speed(cq: CallbackQuery, state: FSMContext):
    speed_map = {"admin:speed:fast": SPEED_FAST, "admin:speed:medium": SPEED_MEDIUM, "admin:speed:slow": SPEED_SLOW}
    speed = speed_map.get(cq.data, SPEED_MEDIUM)
    await state.update_data(speed=speed)
    await state.set_state(S.admin_send_count)
    await cq.message.edit_text("Count?")

@router.message(S.admin_send_count)
async def admin_got_count(msg: Message, state: FSMContext):
    try:
        count = int(msg.text.strip())
    except:
        await msg.answer("Number!")
        return
    
    data = await state.get_data()
    d = load()
    devices = await get_all_online_devices(d)
    if not devices:
        await msg.answer("No online devices!")
        return
    
    await state.clear()
    await run_sms_blast(msg.bot, msg, msg.from_user.id, data["number"], data["message"], count, devices, data.get("speed", SPEED_MEDIUM))

# =================================================
# USER: CREDITS, REDEEM, REFER
# =================================================

@router.callback_query(F.data == "user:credits")
async def user_credits(cq: CallbackQuery):
    d = load()
    uid = cq.from_user.id
    await cq.answer(f"💰 Credits: {get_user_credits(uid, d)}", True)

@router.callback_query(F.data == "user:redeem")
async def user_redeem(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.redeem_code)
    await cq.message.edit_text("Enter redeem code:", reply_markup=back_btn("user:home"))

@router.message(S.redeem_code)
async def user_redeem_done(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    code = msg.text.strip().upper()
    
    codes = d.get("redeem_codes", {})
    if code not in codes:
        await msg.answer(f"{CROSS} Invalid code!")
        return
    
    data = codes[code]
    if data.get("uses_left", 0) <= 0:
        await msg.answer(f"{CROSS} Expired!")
        return
    
    if uid in data.get("used_by", []):
        await msg.answer(f"{CROSS} Already used!")
        return
    
    credits = data["credits"]
    add_credits(uid, credits, d)
    data["uses_left"] = data.get("uses_left", 1) - 1
    data.setdefault("used_by", []).append(uid)
    save(d)
    await state.clear()
    await msg.answer(f"{GIFT} +{credits} credits!\nBalance: {get_user_credits(uid, d)}")

@router.callback_query(F.data == "user:refer")
async def user_refer(cq: CallbackQuery):
    d = load()
    uid = cq.from_user.id
    code = generate_refer_code(uid, d)
    save(d)
    me = await cq.bot.get_me()
    await cq.message.edit_text(
        f"👥 Referral\n\nYour Code: {code}\n\nLink:\nhttps://t.me/{me.username}?start={code}",
        reply_markup=back_btn("user:home")
    )

@router.callback_query(F.data == "user:history")
async def user_history(cq: CallbackQuery):
    d = load()
    uid = cq.from_user.id
    udata = d["users"].get(str(uid), {})
    await cq.message.edit_text(
        f"📜 Your History\n\n"
        f"💰 Credits: {udata.get('credits', 0)}\n"
        f"📤 SMS Sent: {udata.get('uses', 0)}\n"
        f"📅 Joined: {fmt_time(udata.get('joined_at', 0))}",
        reply_markup=back_btn("user:home")
    )

@router.callback_query(F.data == "user:video")
async def user_video(cq: CallbackQuery):
    d = load()
    videos = d.get("videos", [])
    if videos:
        vid = random.choice(videos)
        await cq.bot.send_video(cq.message.chat.id, vid, caption="📹 Enjoy!")
    else:
        await cq.answer("No videos!", True)

# =================================================
# VIDEOS
# =================================================

@router.callback_query(F.data == "owner:videos:menu")
async def videos_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    videos = d.get("videos", [])
    rows = [[InlineKeyboardButton(text="➕ Add Video", callback_data="owner:videos:add")]]
    for i, v in enumerate(videos, 1):
        rows.append([InlineKeyboardButton(text=f"Video #{i}", callback_data="noop"),
                     InlineKeyboardButton(text="🗑", callback_data=f"owner:videos:del:{i-1}")])
    rows.append([InlineKeyboardButton(text="🔙 Back", callback_data="owner:home")])
    await cq.message.edit_text(f"{VIDEO} Videos: {len(videos)}", reply_markup=InlineKeyboardMarkup(inline_keyboard=rows))

@router.callback_query(F.data == "owner:videos:add")
async def video_add(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.add_video)
    await cq.message.edit_text("Send a video:", reply_markup=back_btn("owner:videos:menu"))

@router.message(S.add_video, F.video)
async def video_add_done(msg: Message, state: FSMContext):
    d = load()
    d.setdefault("videos", []).append(msg.video.file_id)
    save(d)
    await state.clear()
    await msg.answer(f"{CHECK} Video added!", reply_markup=back_btn("owner:videos:menu"))

@router.callback_query(F.data.startswith("owner:videos:del:"))
async def video_del(cq: CallbackQuery):
    d = load()
    idx = int(cq.data.split(":")[-1])
    videos = d.get("videos", [])
    if 0 <= idx < len(videos):
        videos.pop(idx)
        d["videos"] = videos
        save(d)
        await cq.answer("🗑 Removed!")
    await videos_menu(cq, None)

# =================================================
# OWNERS & ADMINS
# =================================================

@router.callback_query(F.data == "owner:owners:menu")
async def owners_menu(cq: CallbackQuery):
    d = load()
    owners = d.get("owners", [])
    rows = []
    if len(owners) < 6:
        rows.append([InlineKeyboardButton(text="➕ Add", callback_data="owner:owners:add")])
    for o in owners:
        rows.append([InlineKeyboardButton(text=f"{CROWN} {o}", callback_data="noop"),
                     InlineKeyboardButton(text="🗑", callback_data=f"owner:owners:del:{o}") if o != MAIN_OWNER else None])
    rows = [r for r in rows if r]
    rows.append([InlineKeyboardButton(text="🔙 Back", callback_data="owner:home")])
    await cq.message.edit_text(f"{CROWN} Owners: {len(owners)}", reply_markup=InlineKeyboardMarkup(inline_keyboard=rows))

@router.callback_query(F.data == "owner:owners:add")
async def owner_add(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.add_owner)
    await cq.message.edit_text("Send User ID:", reply_markup=back_btn("owner:owners:menu"))

@router.message(S.add_owner)
async def owner_add_done(msg: Message, state: FSMContext):
    d = load()
    try:
        uid = int(msg.text.strip())
    except:
        await msg.answer("Send number!")
        return
    if uid not in d["owners"] and len(d["owners"]) < 6:
        d["owners"].append(uid)
        save(d)
    await state.clear()
    await msg.answer(f"{CHECK} Added!", reply_markup=back_btn("owner:owners:menu"))

@router.callback_query(F.data.startswith("owner:owners:del:"))
async def owner_del(cq: CallbackQuery):
    d = load()
    uid = int(cq.data.split(":")[-1])
    if uid != MAIN_OWNER and uid in d["owners"]:
        d["owners"].remove(uid)
        save(d)
        await cq.answer("🗑 Removed!")
    await owners_menu(cq)

@router.callback_query(F.data == "owner:admins:menu")
async def admins_menu(cq: CallbackQuery):
    d = load()
    admins = d.get("admins", [])
    rows = [[InlineKeyboardButton(text="➕ Add", callback_data="owner:admins:add")]]
    for a in admins:
        rows.append([InlineKeyboardButton(text=f"{SHIELD} {a}", callback_data="noop"),
                     InlineKeyboardButton(text="🗑", callback_data=f"owner:admins:del:{a}")])
    rows.append([InlineKeyboardButton(text="🔙 Back", callback_data="owner:home")])
    await cq.message.edit_text(f"{SHIELD} Admins: {len(admins)}", reply_markup=InlineKeyboardMarkup(inline_keyboard=rows))

@router.callback_query(F.data == "owner:admins:add")
async def admin_add(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.add_admin)
    await cq.message.edit_text("Send User ID:", reply_markup=back_btn("owner:admins:menu"))

@router.message(S.add_admin)
async def admin_add_done(msg: Message, state: FSMContext):
    d = load()
    try:
        uid = int(msg.text.strip())
    except:
        await msg.answer("Send number!")
        return
    if uid not in d["admins"] and not is_owner(uid, d):
        d["admins"].append(uid)
        save(d)
    await state.clear()
    await msg.answer(f"{CHECK} Added!", reply_markup=back_btn("owner:admins:menu"))

@router.callback_query(F.data.startswith("owner:admins:del:"))
async def admin_del(cq: CallbackQuery):
    d = load()
    uid = int(cq.data.split(":")[-1])
    if uid in d["admins"]:
        d["admins"].remove(uid)
        save(d)
        await cq.answer("🗑 Removed!")
    await admins_menu(cq)

# =================================================
# USERS LIST
# =================================================

@router.callback_query(F.data.in_({"owner:users:list", "admin:users:list"}))
async def users_list(cq: CallbackQuery):
    d = load()
    users = d.get("users", {})
    msg = f"👥 Users ({len(users)})\n\n"
    for i, (uid, data) in enumerate(list(users.items())[:20], 1):
        msg += f"{i}. {data.get('name', 'Unknown')} | {uid} | 💰{data.get('credits', 0)}\n"
    if len(users) > 20:
        msg += f"\n... and {len(users)-20} more"
    prefix = "owner" if is_owner(cq.from_user.id, d) else "admin"
    await cq.message.edit_text(msg, reply_markup=back_btn(f"{prefix}:home"))

# =================================================
# CREDITS
# =================================================

@router.callback_query(F.data == "owner:credits:add")
async def credits_add(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.add_credits_uid)
    await cq.message.edit_text("User ID:", reply_markup=back_btn("owner:home"))

@router.message(S.add_credits_uid)
async def credits_add_uid(msg: Message, state: FSMContext):
    try:
        uid = int(msg.text.strip())
        await state.update_data(uid=uid)
        await state.set_state(S.add_credits_amount)
        await msg.answer("Amount:")
    except:
        await msg.answer("Send number!")

@router.message(S.add_credits_amount)
async def credits_add_amount(msg: Message, state: FSMContext):
    try:
        amount = int(msg.text.strip())
        data = await state.get_data()
        d = load()
        add_credits(data["uid"], amount, d, True)
        save(d)
        await state.clear()
        await msg.answer(f"{CHECK} +{amount} credits added!", reply_markup=back_btn("owner:home"))
    except:
        await msg.answer("Send number!")

@router.callback_query(F.data == "owner:redeem:menu")
async def redeem_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    codes = d.get("redeem_codes", {})
    rows = [[InlineKeyboardButton(text="➕ Generate", callback_data="owner:redeem:gen")]]
    for code, data in codes.items():
        rows.append([InlineKeyboardButton(text=f"{code} ({data.get('uses_left',0)} left)", callback_data="noop"),
                     InlineKeyboardButton(text="🗑", callback_data=f"owner:redeem:del:{code}")])
    rows.append([InlineKeyboardButton(text="🔙 Back", callback_data="owner:home")])
    await cq.message.edit_text(f"🎁 Redeem Codes: {len(codes)}", reply_markup=InlineKeyboardMarkup(inline_keyboard=rows))

@router.callback_query(F.data == "owner:redeem:gen")
async def redeem_gen(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.gen_redeem_credits)
    await cq.message.edit_text("Credits per code:", reply_markup=back_btn("owner:redeem:menu"))

@router.message(S.gen_redeem_credits)
async def redeem_gen_credits(msg: Message, state: FSMContext):
    try:
        credits = int(msg.text.strip())
        await state.update_data(credits=credits)
        await state.set_state(S.gen_redeem_uses)
        await msg.answer("How many uses?")
    except:
        await msg.answer("Send number!")

@router.message(S.gen_redeem_uses)
async def redeem_gen_uses(msg: Message, state: FSMContext):
    try:
        uses = int(msg.text.strip())
        data = await state.get_data()
        d = load()
        code = "GIFT" + "".join(random.choices(string.ascii_uppercase + string.digits, k=8))
        d.setdefault("redeem_codes", {})[code] = {
            "credits": data["credits"],
            "uses_left": uses,
            "created_at": int(time.time()),
            "used_by": []
        }
        save(d)
        await state.clear()
        await msg.answer(f"{GIFT} Code: {code}\n{data['credits']} credits x {uses} uses")
    except:
        await msg.answer("Send number!")

@router.callback_query(F.data.startswith("owner:redeem:del:"))
async def redeem_del(cq: CallbackQuery):
    d = load()
    code = cq.data.split(":")[-1]
    if code in d.get("redeem_codes", {}):
        del d["redeem_codes"][code]
        save(d)
        await cq.answer("🗑 Deleted!")
    await redeem_menu(cq, None)

# =================================================
# BROADCAST
# =================================================

@router.callback_query(F.data.in_({"owner:broadcast", "admin:broadcast"}))
async def broadcast_start(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.broadcast)
    prefix = "owner" if is_owner(cq.from_user.id, load()) else "admin"
    await cq.message.edit_text("Send broadcast message:", reply_markup=back_btn(f"{prefix}:home"))

@router.message(S.broadcast)
async def broadcast_do(msg: Message, state: FSMContext):
    d = load()
    uid = msg.from_user.id
    text = msg.text or msg.caption or "Broadcast"
    ok = 0
    for uid_str in d.get("users", {}):
        try:
            await msg.bot.send_message(int(uid_str), f"{BELL} {text}")
            ok += 1
            await asyncio.sleep(0.05)
        except:
            pass
    await state.clear()
    await msg.answer(f"{CHECK} Broadcast sent to {ok} users", reply_markup=back_btn("owner:home" if is_owner(uid, d) else "admin:home"))

# =================================================
# FORCE JOIN
# =================================================

@router.callback_query(F.data == "owner:fj:menu")
async def fj_menu(cq: CallbackQuery, state: FSMContext):
    d = load()
    fj = d.get("force_join", {})
    status = f"{CHECK} ON" if fj.get("enabled") else f"{CROSS} OFF"
    channels = fj.get("channels", [])
    text = f"🔗 Force Join\nStatus: {status}\nChannels: {len(channels)}\n\n"
    for ch in channels:
        text += f"• {ch.get('title', 'Channel')} | {ch['link']}\n"
    
    rows = [
        [InlineKeyboardButton(text="➕ Add Channel", callback_data="owner:fj:add")],
        [InlineKeyboardButton(text="🔄 Toggle", callback_data="owner:fj:toggle")],
        [InlineKeyboardButton(text="🔙 Back", callback_data="owner:home")]
    ]
    await cq.message.edit_text(text, reply_markup=InlineKeyboardMarkup(inline_keyboard=rows))

@router.callback_query(F.data == "owner:fj:add")
async def fj_add(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.fj_add_channel)
    await cq.message.edit_text("Send channel ID (e.g. -100123456):", reply_markup=back_btn("owner:fj:menu"))

@router.message(S.fj_add_channel)
async def fj_add_channel(msg: Message, state: FSMContext):
    try:
        ch_id = int(msg.text.strip())
        await state.update_data(ch_id=ch_id)
        await state.set_state(S.fj_add_link)
        await msg.answer("Send invite link:")
    except:
        await msg.answer("Send number!")

@router.message(S.fj_add_link)
async def fj_add_link(msg: Message, state: FSMContext):
    link = msg.text.strip()
    data = await state.get_data()
    d = load()
    d.setdefault("force_join", {}).setdefault("channels", [])
    d["force_join"]["channels"].append({
        "id": str(data["ch_id"]),
        "link": link,
        "title": "Channel",
        "required": True
    })
    save(d)
    await state.clear()
    await msg.answer(f"{CHECK} Added!", reply_markup=back_btn("owner:fj:menu"))

@router.callback_query(F.data == "owner:fj:toggle")
async def fj_toggle(cq: CallbackQuery):
    d = load()
    d["force_join"]["enabled"] = not d["force_join"].get("enabled", False)
    save(d)
    await cq.answer(f"Status: {'ON' if d['force_join']['enabled'] else 'OFF'}", True)
    await fj_menu(cq, None)

# =================================================
# BAN/UNBAN
# =================================================

@router.callback_query(F.data.in_({"owner:ban", "admin:ban"}))
async def ban_start(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.ban_user)
    prefix = "owner" if is_owner(cq.from_user.id, load()) else "admin"
    await cq.message.edit_text("User ID to ban:", reply_markup=back_btn(f"{prefix}:home"))

@router.message(S.ban_user)
async def ban_do(msg: Message, state: FSMContext):
    try:
        uid = int(msg.text.strip())
        d = load()
        if uid not in d["banned"]:
            d["banned"].append(uid)
            save(d)
        await state.clear()
        await msg.answer(f"{CROSS} Banned: {uid}", reply_markup=back_btn("owner:home"))
    except:
        await msg.answer("Send number!")

@router.callback_query(F.data.in_({"owner:unban:menu", "admin:unban:menu"}))
async def unban_menu(cq: CallbackQuery):
    d = load()
    banned = d.get("banned", [])
    rows = [[InlineKeyboardButton(text=f"Unban {uid}", callback_data=f"unban:{uid}")] for uid in banned]
    rows.append([InlineKeyboardButton(text="🔙 Back", callback_data="owner:home")])
    await cq.message.edit_text(f"🚫 Banned: {len(banned)}", reply_markup=InlineKeyboardMarkup(inline_keyboard=rows))

@router.callback_query(F.data.startswith("unban:"))
async def unban_do(cq: CallbackQuery):
    uid = int(cq.data.split(":")[1])
    d = load()
    if uid in d.get("banned", []):
        d["banned"].remove(uid)
        save(d)
        await cq.answer(f"✅ Unbanned {uid}", True)
    await unban_menu(cq)

# =================================================
# PROTECT NUMBER
# =================================================

@router.callback_query(F.data == "owner:protect")
async def protect_start(cq: CallbackQuery, state: FSMContext):
    await state.set_state(S.protect_number)
    await cq.message.edit_text("Number to protect (e.g. +919876543210):", reply_markup=back_btn("owner:home"))

@router.message(S.protect_number)
async def protect_do(msg: Message, state: FSMContext):
    number = msg.text.strip()
    if not number.replace("+", "").replace(" ", "").isdigit():
        await msg.answer("Invalid number!")
        return
    PROTECTED_NUMBERS[number] = msg.from_user.id
    d = load()
    d["protected_numbers"] = PROTECTED_NUMBERS
    save(d)
    await state.clear()
    await msg.answer(f"{LOCK} Protected: {number}", reply_markup=back_btn("owner:home"))

@router.callback_query(F.data == "owner:protect")
async def protect_list(cq: CallbackQuery):
    d = load()
    protected = d.get("protected_numbers", {})
    if not protected:
        await cq.answer("No protected numbers!", True)
        return
    text = f"{LOCK} Protected Numbers\n\n"
    for num, uid in protected.items():
        text += f"{num} | {uid}\n"
    await cq.message.edit_text(text, reply_markup=back_btn("owner:home"))

# =================================================
# LOGS EXPORT
# =================================================

@router.callback_query(F.data == "owner:logs")
async def export_logs(cq: CallbackQuery):
    d = load()
    text = f"=== POWER BOT FULL LOGS ===\n"
    text += f"Generated: {datetime.now()}\n\n"
    text += json.dumps(d, indent=2, default=str)
    file = BufferedInputFile(text.encode(), filename=f"logs_{int(time.time())}.txt")
    await cq.message.answer_document(file, caption="📜 Full Logs")

# =================================================
# RUN BOT
# =================================================

async def background_scanner(bot: Bot):
    global CACHED_DEVICES, SCANNING_IN_PROGRESS
    while True:
        try:
            d = load()
            CACHED_DEVICES = await get_all_online_devices(d)
        except Exception as e:
            log.error(f"Scanner error: {e}")
        await asyncio.sleep(60)

async def main():
    bot = Bot(token=BOT_TOKEN)
    dp = Dispatcher(storage=MemoryStorage())
    dp.include_router(router)
    
    asyncio.create_task(background_scanner(bot))
    
    await bot.send_message(MAIN_OWNER, f"{ROCKET} Power Bot {_VERSION} started!")
    log.info("Bot started!")
    
    await dp.start_polling(bot)

if __name__ == "__main__":
    asyncio.run(main())
