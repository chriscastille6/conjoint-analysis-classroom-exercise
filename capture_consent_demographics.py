#!/usr/bin/env python3
# Location: /cnjoint analysis/capture_consent_demographics.py
# Purpose: Capture screenshots of consent and demographics forms for IRB Appendix
# Why: We need visual documentation of both forms for the IRB application
# Relevant Files: student_survey.html, IRB files/Conjoint_Analysis_NonExempt_IRB_Application.Rmd

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
import time
import os

def capture_consent_and_demographics():
    """Capture screenshots of consent and demographics pages"""
    
    # Set up Chrome options
    chrome_options = Options()
    chrome_options.add_argument('--headless')
    chrome_options.add_argument('--window-size=1200,900')
    chrome_options.add_argument('--force-device-scale-factor=1')
    
    driver = webdriver.Chrome(options=chrome_options)
    
    try:
        # Navigate to the student survey
        driver.get('http://localhost:8081/student_survey.html')
        time.sleep(2)
        
        # Capture welcome page with anonymity notice
        print("Capturing page 1: Welcome with Anonymity Notice...")
        driver.save_screenshot('screenshots/01_welcome_anonymity.png')
        
        # Click to consent form
        driver.execute_script("showPage(2);")
        time.sleep(1)
        
        # Capture consent form
        print("Capturing page 2: Informed Consent Form...")
        driver.save_screenshot('screenshots/02_informed_consent.png')
        
        # Click to demographics form
        driver.execute_script("showPage(3);")
        time.sleep(1)
        
        # Capture demographics form (empty)
        print("Capturing page 3: Demographics Form (empty)...")
        driver.save_screenshot('screenshots/03_demographics_form.png')
        
        # Fill in demographics for a completed example
        driver.execute_script("""
            document.getElementById('ageInput').value = '22';
            document.querySelector('input[name="gender"][value="Female"]').checked = true;
            document.getElementById('demographicsNextBtn').disabled = false;
        """)
        time.sleep(0.5)
        
        # Capture demographics form (filled)
        print("Capturing page 3: Demographics Form (filled example)...")
        driver.save_screenshot('screenshots/03_demographics_form_filled.png')
        
        print("\n✓ Successfully captured consent and demographics screenshots")
        print("  - screenshots/01_welcome_anonymity.png")
        print("  - screenshots/02_informed_consent.png")
        print("  - screenshots/03_demographics_form.png")
        print("  - screenshots/03_demographics_form_filled.png")
        
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
    finally:
        driver.quit()

if __name__ == '__main__':
    # Create screenshots directory if it doesn't exist
    os.makedirs('screenshots', exist_ok=True)
    capture_consent_and_demographics()



