import requests
import json

# Localhost test (VPS pe hi chal rahe ho toh)
URL = "http://localhost:8000/chat"

# Ya public IP se test karna hai toh:
# URL = "http://13.127.213.142:8000/chat"

payload = {
    "prompt": "Hello, kaise ho?",
    "model": "deepseek-r1:1.5b"
}

try:
    print("⏳ Calling API...")
    response = requests.post(URL, json=payload, timeout=30)
    
    print("✅ Status Code:", response.status_code)
    print("📦 Raw Response:", response.text)
    
    if response.status_code == 200:
        data = response.json()
        print("\n🤖 AI Response:", data.get("response", "No response"))
        print("📦 Model:", data.get("model", "unknown"))
    else:
        print("❌ Error:", response.status_code, response.text)
        
except requests.exceptions.ConnectionError:
    print("❌ Server connect nahi ho pa raha!")
    print("💡 Check karo: pm2 status")
except Exception as e:
    print(f"❌ Error: {e}")
