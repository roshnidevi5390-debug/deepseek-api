import os
import logging
from datetime import datetime
from dotenv import load_dotenv
from telegram import Update, InlineKeyboardButton, InlineKeyboardMarkup, InputFile
from telegram.ext import Application, CommandHandler, ContextTypes, CallbackQueryHandler, ConversationHandler, MessageHandler, filters
from telegram.error import BadRequest
import requests

load_dotenv()

TOKEN = os.getenv("BOT_TOKEN", "8755254812:AAENJ01ux23yPMGuXLL1N_RNQWm7aHYOMpM")
OWNER_ID = int(os.getenv("OWNER_ID", 7651030474))

logging.basicConfig(format='%(asctime)s - %(name)s - %(levelname)s - %(message)s', level=logging.INFO)
logger = logging.getLogger(__name__)

# Conversation states
TOKEN_INPUT, NAME_INPUT, BIO_INPUT, PHOTO_INPUT = range(4)
temp_data = {}

def get_bot_info(bot_token):
    """Get bot info using bot token"""
    try:
        url = f"https://api.telegram.org/bot{bot_token}/getMe"
        response = requests.get(url, timeout=10)
        if response.status_code == 200:
            data = response.json()
            if data.get("ok"):
                return data["result"]
        return None
    except:
        return None

def update_bot_name(bot_token, new_name):
    """Update bot name"""
    try:
        url = f"https://api.telegram.org/bot{bot_token}/setMyName"
        response = requests.post(url, json={"name": new_name}, timeout=10)
        return response.json().get("ok", False)
    except:
        return False

def update_bot_bio(bot_token, new_bio):
    """Update bot bio"""
    try:
        url = f"https://api.telegram.org/bot{bot_token}/setMyDescription"
        response = requests.post(url, json={"description": new_bio}, timeout=10)
        return response.json().get("ok", False)
    except:
        return False

def update_bot_photo(bot_token, photo_file):
    """Update bot photo"""
    try:
        url = f"https://api.telegram.org/bot{bot_token}/setMyPhoto"
        files = {"photo": photo_file}
        response = requests.post(url, files=files, timeout=30)
        return response.json().get("ok", False)
    except:
        return False

def delete_bot_photo(bot_token):
    """Delete bot photo"""
    try:
        url = f"https://api.telegram.org/bot{bot_token}/deleteMyPhoto"
        response = requests.post(url, timeout=10)
        return response.json().get("ok", False)
    except:
        return False

async def start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    user = update.effective_user
    if user.id != OWNER_ID:
        await update.message.reply_text("❌ You are not authorized to use this bot!")
        return
    
    text = """
🤖 **Bot Editor Bot**

Send me a bot token to start editing.

📌 **Commands:**
/token - Add new bot token
/list - List all bots
/edit - Edit bot (name, bio, photo)
/help - Show this help

🔐 **You can edit:**
- Bot Name
- Bot Bio / Description
- Bot Profile Photo
"""
    keyboard = [
        [InlineKeyboardButton("➕ Add Token", callback_data="add_token")],
        [InlineKeyboardButton("📋 List Bots", callback_data="list_bots")],
        [InlineKeyboardButton("✏️ Edit Bot", callback_data="edit_bot")]
    ]
    await update.message.reply_text(text, parse_mode="Markdown", reply_markup=InlineKeyboardMarkup(keyboard))

async def add_token_start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    user = update.effective_user
    if user.id != OWNER_ID:
        await update.message.reply_text("❌ You are not authorized!")
        return ConversationHandler.END
    
    await update.message.reply_text(
        "📝 **Add Bot Token**\n\n"
        "Send me the bot token:\n"
        "Example: `1234567890:ABCdefGHIjklMNOpqrsTUVwxyz`",
        parse_mode="Markdown"
    )
    return TOKEN_INPUT

async def add_token_receive(update: Update, context: ContextTypes.DEFAULT_TYPE):
    token = update.message.text.strip()
    
    # Validate token
    bot_info = get_bot_info(token)
    if not bot_info:
        await update.message.reply_text("❌ Invalid bot token! Please check and try again.")
        return TOKEN_INPUT
    
    # Save token
    if "bots" not in temp_data:
        temp_data["bots"] = {}
    
    bot_id = bot_info["id"]
    temp_data["bots"][bot_id] = {
        "token": token,
        "name": bot_info.get("first_name", "Unknown"),
        "username": bot_info.get("username", "Unknown"),
        "added_date": datetime.now().isoformat()
    }
    
    await update.message.reply_text(
        f"✅ **Bot Added Successfully!**\n\n"
        f"🤖 Name: {bot_info.get('first_name', 'Unknown')}\n"
        f"📛 Username: @{bot_info.get('username', 'Unknown')}\n"
        f"🆔 ID: `{bot_id}`\n\n"
        f"Use `/edit` to edit this bot.",
        parse_mode="Markdown"
    )
    return ConversationHandler.END

async def list_bots(update: Update, context: ContextTypes.DEFAULT_TYPE):
    user = update.effective_user
    if user.id != OWNER_ID:
        await update.message.reply_text("❌ You are not authorized!")
        return
    
    if "bots" not in temp_data or not temp_data["bots"]:
        await update.message.reply_text("📭 No bots added yet!\nUse `/token` to add one.")
        return
    
    text = "📋 **Your Bots:**\n\n"
    for bot_id, bot in temp_data["bots"].items():
        text += f"🤖 {bot['name']}\n"
        text += f"   📛 @{bot['username']}\n"
        text += f"   🆔 `{bot_id}`\n"
        text += f"   📅 Added: {bot['added_date'][:10]}\n\n"
    
    await update.message.reply_text(text, parse_mode="Markdown")

async def edit_bot_start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    user = update.effective_user
    if user.id != OWNER_ID:
        await update.message.reply_text("❌ You are not authorized!")
        return
    
    if "bots" not in temp_data or not temp_data["bots"]:
        await update.message.reply_text("📭 No bots added yet!\nUse `/token` to add one.")
        return
    
    keyboard = []
    for bot_id, bot in temp_data["bots"].items():
        keyboard.append([InlineKeyboardButton(
            f"🤖 {bot['name']} (@{bot['username']})",
            callback_data=f"edit_bot_{bot_id}"
        )])
    
    await update.message.reply_text(
        "✏️ **Select a bot to edit:**",
        parse_mode="Markdown",
        reply_markup=InlineKeyboardMarkup(keyboard)
    )

async def edit_bot_menu(update: Update, context: ContextTypes.DEFAULT_TYPE, bot_id):
    query = update.callback_query
    await query.answer()
    
    bot = temp_data["bots"].get(bot_id)
    if not bot:
        await query.edit_message_text("❌ Bot not found!")
        return
    
    context.user_data["editing_bot_id"] = bot_id
    
    text = f"""
✏️ **Editing:** {bot['name']}

📛 Username: @{bot['username']}
🆔 ID: `{bot_id}`

**What do you want to edit?**
"""
    keyboard = [
        [InlineKeyboardButton("📝 Edit Name", callback_data=f"edit_name_{bot_id}")],
        [InlineKeyboardButton("📄 Edit Bio", callback_data=f"edit_bio_{bot_id}")],
        [InlineKeyboardButton("🖼️ Edit Photo", callback_data=f"edit_photo_{bot_id}")],
        [InlineKeyboardButton("🗑️ Delete Photo", callback_data=f"del_photo_{bot_id}")],
        [InlineKeyboardButton("🔙 Back", callback_data="back_to_edit")]
    ]
    await query.edit_message_text(text, parse_mode="Markdown", reply_markup=InlineKeyboardMarkup(keyboard))

async def edit_name_start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    query = update.callback_query
    await query.answer()
    
    bot_id = int(query.data.split("_")[2])
    context.user_data["editing_bot_id"] = bot_id
    
    await query.edit_message_text(
        "📝 **Edit Bot Name**\n\n"
        "Send the new name for the bot:\n"
        "Example: `My Awesome Bot`",
        parse_mode="Markdown"
    )
    return NAME_INPUT

async def edit_name_receive(update: Update, context: ContextTypes.DEFAULT_TYPE):
    new_name = update.message.text.strip()
    bot_id = context.user_data.get("editing_bot_id")
    
    if not bot_id or bot_id not in temp_data["bots"]:
        await update.message.reply_text("❌ Bot not found!")
        return ConversationHandler.END
    
    bot = temp_data["bots"][bot_id]
    token = bot["token"]
    
    success = update_bot_name(token, new_name)
    if success:
        temp_data["bots"][bot_id]["name"] = new_name
        await update.message.reply_text(f"✅ **Bot name updated to:** `{new_name}`", parse_mode="Markdown")
    else:
        await update.message.reply_text("❌ Failed to update bot name!")
    
    return ConversationHandler.END

async def edit_bio_start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    query = update.callback_query
    await query.answer()
    
    bot_id = int(query.data.split("_")[2])
    context.user_data["editing_bot_id"] = bot_id
    
    await query.edit_message_text(
        "📄 **Edit Bot Bio / Description**\n\n"
        "Send the new bio for the bot:\n"
        "Example: `This bot helps you manage your tasks.`",
        parse_mode="Markdown"
    )
    return BIO_INPUT

async def edit_bio_receive(update: Update, context: ContextTypes.DEFAULT_TYPE):
    new_bio = update.message.text.strip()
    bot_id = context.user_data.get("editing_bot_id")
    
    if not bot_id or bot_id not in temp_data["bots"]:
        await update.message.reply_text("❌ Bot not found!")
        return ConversationHandler.END
    
    bot = temp_data["bots"][bot_id]
    token = bot["token"]
    
    success = update_bot_bio(token, new_bio)
    if success:
        await update.message.reply_text(f"✅ **Bot bio updated!**", parse_mode="Markdown")
    else:
        await update.message.reply_text("❌ Failed to update bot bio!")
    
    return ConversationHandler.END

async def edit_photo_start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    query = update.callback_query
    await query.answer()
    
    bot_id = int(query.data.split("_")[2])
    context.user_data["editing_bot_id"] = bot_id
    
    await query.edit_message_text(
        "🖼️ **Edit Bot Photo**\n\n"
        "Send a photo to set as the bot's profile picture.\n"
        "Photo should be square and at least 100x100 pixels.",
        parse_mode="Markdown"
    )
    return PHOTO_INPUT

async def edit_photo_receive(update: Update, context: ContextTypes.DEFAULT_TYPE):
    bot_id = context.user_data.get("editing_bot_id")
    
    if not bot_id or bot_id not in temp_data["bots"]:
        await update.message.reply_text("❌ Bot not found!")
        return ConversationHandler.END
    
    if not update.message.photo:
        await update.message.reply_text("❌ Please send a photo!")
        return PHOTO_INPUT
    
    bot = temp_data["bots"][bot_id]
    token = bot["token"]
    
    try:
        photo_file = await update.message.photo[-1].get_file()
        photo_bytes = await photo_file.download_as_bytearray()
        
        success = update_bot_photo(token, photo_bytes)
        if success:
            await update.message.reply_text("✅ **Bot photo updated successfully!**", parse_mode="Markdown")
        else:
            await update.message.reply_text("❌ Failed to update bot photo!")
    except Exception as e:
        await update.message.reply_text(f"❌ Error: {str(e)}")
    
    return ConversationHandler.END

async def delete_photo(update: Update, context: ContextTypes.DEFAULT_TYPE):
    query = update.callback_query
    await query.answer()
    
    bot_id = int(query.data.split("_")[2])
    
    if bot_id not in temp_data["bots"]:
        await query.edit_message_text("❌ Bot not found!")
        return
    
    bot = temp_data["bots"][bot_id]
    token = bot["token"]
    
    success = delete_bot_photo(token)
    if success:
        await query.edit_message_text("✅ **Bot photo deleted successfully!**", parse_mode="Markdown")
    else:
        await query.edit_message_text("❌ Failed to delete bot photo!")

async def cancel(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text("❌ Cancelled!")
    return ConversationHandler.END

async def handle_callbacks(update: Update, context: ContextTypes.DEFAULT_TYPE):
    query = update.callback_query
    await query.answer()
    
    data = query.data
    
    if data == "add_token":
        await add_token_start(update, context)
    
    elif data == "list_bots":
        await list_bots(update, context)
    
    elif data == "edit_bot":
        await edit_bot_start(update, context)
    
    elif data == "back_to_edit":
        await edit_bot_start(update, context)
    
    elif data.startswith("edit_bot_"):
        bot_id = int(data.split("_")[2])
        await edit_bot_menu(update, context, bot_id)
    
    elif data.startswith("edit_name_"):
        await edit_name_start(update, context)
    
    elif data.startswith("edit_bio_"):
        await edit_bio_start(update, context)
    
    elif data.startswith("edit_photo_"):
        await edit_photo_start(update, context)
    
    elif data.startswith("del_photo_"):
        await delete_photo(update, context)

async def help_cmd(update: Update, context: ContextTypes.DEFAULT_TYPE):
    text = """
🤖 **Bot Editor Bot**

📌 **Commands:**
/token - Add new bot token
/list - List all bots
/edit - Edit bot (name, bio, photo)
/help - Show this help

🔐 **You can edit:**
- Bot Name
- Bot Bio / Description
- Bot Profile Photo

📝 **How to use:**
1. `/token` → Send bot token
2. `/edit` → Select bot to edit
3. Choose what to edit (Name/Bio/Photo)
4. Send new value
"""
    await update.message.reply_text(text, parse_mode="Markdown")

def main():
    app = Application.builder().token(TOKEN).build()
    
    # Conversation handlers
    token_conv = ConversationHandler(
        entry_points=[
            CommandHandler("token", add_token_start),
            CallbackQueryHandler(handle_callbacks, pattern="add_token")
        ],
        states={
            TOKEN_INPUT: [MessageHandler(filters.TEXT & ~filters.COMMAND, add_token_receive)]
        },
        fallbacks=[CommandHandler("cancel", cancel)]
    )
    
    name_conv = ConversationHandler(
        entry_points=[CallbackQueryHandler(handle_callbacks, pattern="^edit_name_")],
        states={
            NAME_INPUT: [MessageHandler(filters.TEXT & ~filters.COMMAND, edit_name_receive)]
        },
        fallbacks=[CommandHandler("cancel", cancel)]
    )
    
    bio_conv = ConversationHandler(
        entry_points=[CallbackQueryHandler(handle_callbacks, pattern="^edit_bio_")],
        states={
            BIO_INPUT: [MessageHandler(filters.TEXT & ~filters.COMMAND, edit_bio_receive)]
        },
        fallbacks=[CommandHandler("cancel", cancel)]
    )
    
    photo_conv = ConversationHandler(
        entry_points=[CallbackQueryHandler(handle_callbacks, pattern="^edit_photo_")],
        states={
            PHOTO_INPUT: [MessageHandler(filters.PHOTO, edit_photo_receive)]
        },
        fallbacks=[CommandHandler("cancel", cancel)]
    )
    
    app.add_handler(token_conv)
    app.add_handler(name_conv)
    app.add_handler(bio_conv)
    app.add_handler(photo_conv)
    app.add_handler(CommandHandler("start", start))
    app.add_handler(CommandHandler("help", help_cmd))
    app.add_handler(CommandHandler("list", list_bots))
    app.add_handler(CommandHandler("edit", edit_bot_start))
    app.add_handler(CallbackQueryHandler(handle_callbacks))
    
    print("="*50)
    print("🤖 BOT EDITOR BOT")
    print("="*50)
    print(f"✅ Bot Token: {TOKEN[:20]}...")
    print(f"✅ Owner ID: {OWNER_ID}")
    print("="*50)
    
    app.run_polling()

if __name__ == "__main__":
    main()
