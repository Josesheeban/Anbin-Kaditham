import firebase_admin
from firebase_admin import credentials, firestore
import requests
from bs4 import BeautifulSoup
from datetime import datetime

# ==========================================
# 1. SETUP FIREBASE
# ==========================================
# Make sure you have your 'serviceAccountKey.json' file in the same folder.
if not firebase_admin._apps:
    cred = credentials.Certificate("serviceAccountKey.json")
    firebase_admin.initialize_app(cred)

db = firestore.client()

# ==========================================
# 2. THE FIX: ROBUST SCRAPING LOGIC
# ==========================================
def get_full_reading_text(url):
    try:
        headers = {'User-Agent': 'Mozilla/5.0'}
        response = requests.get(url, headers=headers)
        
        if response.status_code != 200:
            print(f"❌ Error: Cannot connect to website (Status Code: {response.status_code})")
            return None

        soup = BeautifulSoup(response.content, 'html.parser')

        # ---------------------------------------------------------
        # 🔧 LOGIC TO GRAB FULL TEXT
        # ---------------------------------------------------------
        
        # 1. Find the div with class 'address'
        reading_element = soup.find('div', class_='address')

        if reading_element:
            # 2. Get all text (removes HTML tags, keeps text like ", 17-19")
            full_text = reading_element.get_text(strip=True)
            # Cleanup extra spaces
            full_text = " ".join(full_text.split())
            return full_text
        
        else:
            # Fallback
            print("⚠️ 'address' class not found. Trying fallback...")
            fallback = soup.find('div', class_='b-verse')
            if fallback:
                text = fallback.get_text(strip=True)
                return text.split("\n")[0] 
            
            return None

    except Exception as e:
        print(f"Error scraping: {e}")
        return None

# ==========================================
# 3. UPDATE FIREBASE
# ==========================================
def update_todays_reading():
    # 1. Get Today's Date
    now = datetime.now()
    today_str = now.strftime('%Y-%m-%d')
    
    # 2. Generate URL
    usccb_date_code = now.strftime('%m%d%y') 
    target_url = f"https://bible.usccb.org/bible/readings/{usccb_date_code}.cfm"

    print(f"🔄 Scraping data for {today_str} from {target_url}...")
    
    # 3. Scrape
    full_reference = get_full_reading_text(target_url)

    if full_reference:
        print(f"✅ Success! Found Reference: '{full_reference}'")
        
        # 4. Upload to Firebase
        data = {
            'date': today_str,
            # ✅ FIX: We write to BOTH fields to overwrite any bad data
            'first_reading': full_reference, 
            'reading1': full_reference,
            'timestamp': firestore.SERVER_TIMESTAMP
        }

        db.collection('daily_readings').document(today_str).set(data, merge=True)
        print("🚀 Firebase Updated Successfully!")
    else:
        print("❌ Failed to scrape data. Element not found.")

if __name__ == "__main__":
    update_todays_reading()