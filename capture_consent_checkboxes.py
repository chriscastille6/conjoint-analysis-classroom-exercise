#!/usr/bin/env python3
# Capture updated consent form with radio button checkboxes

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
import time
import os

chrome_options = Options()
chrome_options.add_argument('--headless')
chrome_options.add_argument('--window-size=1200,900')
chrome_options.add_argument('--force-device-scale-factor=1')

driver = webdriver.Chrome(options=chrome_options)

try:
    driver.get('http://localhost:8081/student_survey.html')
    time.sleep(2)
    
    # Navigate to consent form
    driver.execute_script("showPage(2);")
    time.sleep(1)
    
    # Capture consent form with checkboxes
    print("Capturing updated consent form with radio button checkboxes...")
    driver.save_screenshot('screenshots/02_informed_consent_with_checkboxes.png')
    print("✓ Screenshot saved: screenshots/02_informed_consent_with_checkboxes.png")
    
finally:
    driver.quit()



