#!/usr/bin/env python3
# Capture demographics form with all three fields (age, gender, race)

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
import time
import os

chrome_options = Options()
chrome_options.add_argument('--headless')
chrome_options.add_argument('--window-size=1200,1100')
chrome_options.add_argument('--force-device-scale-factor=1')

driver = webdriver.Chrome(options=chrome_options)

try:
    driver.get('http://localhost:8081/student_survey.html')
    time.sleep(2)
    
    # Navigate to demographics form
    driver.execute_script("showPage(3);")
    time.sleep(1)
    
    # Fill in all three demographic fields for a completed example
    driver.execute_script("""
        document.getElementById('ageInput').value = '22';
        document.querySelector('input[name="gender"][value="Female"]').checked = true;
        document.querySelector('input[name="race"][value="Asian"]').checked = true;
        document.getElementById('demographicsNextBtn').disabled = false;
    """)
    time.sleep(0.5)
    
    # Capture demographics form (filled with all 3 fields)
    print("Capturing demographics form with Age, Gender, and Race fields...")
    driver.save_screenshot('screenshots/03_demographics_form_filled.png')
    print("✓ Screenshot saved: screenshots/03_demographics_form_filled.png")
    
finally:
    driver.quit()


