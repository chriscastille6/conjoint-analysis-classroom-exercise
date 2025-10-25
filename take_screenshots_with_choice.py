#!/usr/bin/env python3
"""
Screenshot script for Conjoint Analysis Classroom Exercise
Captures key pages including a choice task example (Options A and B)
"""

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
import time
import os

def setup_driver():
    """Setup Chrome driver for screenshots"""
    chrome_options = Options()
    chrome_options.add_argument("--headless")  # Run in background
    chrome_options.add_argument("--no-sandbox")
    chrome_options.add_argument("--disable-dev-shm-usage")
    chrome_options.add_argument("--window-size=1400,900")  # Larger window for choice task
    
    driver = webdriver.Chrome(options=chrome_options)
    return driver

def take_screenshots():
    """Take screenshots of key pages including choice task"""
    driver = setup_driver()
    
    try:
        # Create screenshots directory
        os.makedirs("screenshots", exist_ok=True)
        
        # Screenshot 1: Welcome page
        print("Taking screenshot 1: Welcome page...")
        driver.get("http://localhost:8080/student_survey.html")
        time.sleep(3)
        driver.save_screenshot("screenshots/01_welcome_page.png")
        print("✓ Saved 01_welcome_page.png")
        
        # Screenshot 2: Scroll down to see anonymity notice
        print("Taking screenshot 2: Full welcome with anonymity...")
        driver.execute_script("window.scrollTo(0, 300);")
        time.sleep(1)
        driver.save_screenshot("screenshots/02_anonymity_notice.png")
        print("✓ Saved 02_anonymity_notice.png")
        
        # Screenshot 3: Navigate to choice task (Options A and B)
        print("Taking screenshot 3: Choice Task (Options A and B)...")
        driver.execute_script("window.scrollTo(0, 0);")  # Scroll back to top
        time.sleep(1)
        
        # Click through to get to a choice task
        try:
            # Click "Click here to begin"
            start_btn = WebDriverWait(driver, 10).until(
                EC.element_to_be_clickable((By.XPATH, "//button[contains(text(), 'Click here to begin')]"))
            )
            start_btn.click()
            time.sleep(2)
            
            # Click "Begin Survey" to get to choice tasks
            begin_survey_btn = WebDriverWait(driver, 10).until(
                EC.element_to_be_clickable((By.XPATH, "//button[contains(text(), 'Begin Survey')]"))
            )
            begin_survey_btn.click()
            time.sleep(2)
            
            # Now we should be on a choice task - capture it
            driver.execute_script("window.scrollTo(0, 0);")
            time.sleep(1)
            driver.save_screenshot("screenshots/03_choice_task_options_A_and_B.png")
            print("✓ Saved 03_choice_task_options_A_and_B.png")
            
        except Exception as e:
            print(f"Note: Could not navigate to choice task automatically: {e}")
            print("Capturing current view as fallback...")
            driver.save_screenshot("screenshots/03_choice_task_options_A_and_B.png")
        
        # Screenshot 4: Instructor dashboard
        print("Taking screenshot 4: Instructor dashboard...")
        driver.get("http://localhost:8080/instructor_dashboard.html")
        time.sleep(3)
        driver.save_screenshot("screenshots/04_instructor_dashboard.png")
        print("✓ Saved 04_instructor_dashboard.png")
        
        # Screenshot 5: Instructor dashboard - scroll to charts section
        print("Taking screenshot 5: Instructor dashboard charts...")
        driver.execute_script("window.scrollTo(0, 800);")
        time.sleep(2)
        driver.save_screenshot("screenshots/05_instructor_dashboard_charts.png")
        print("✓ Saved 05_instructor_dashboard_charts.png")
        
        print("\n✓ Successfully captured 5 key screenshots!")
        print("\nScreenshots saved to: screenshots/")
        print("  - 01_welcome_page.png")
        print("  - 02_anonymity_notice.png")
        print("  - 03_choice_task_options_A_and_B.png ⭐ NEW")
        print("  - 04_instructor_dashboard.png")
        print("  - 05_instructor_dashboard_charts.png")
        
    except Exception as e:
        print(f"Error taking screenshots: {e}")
        import traceback
        traceback.print_exc()
    
    finally:
        driver.quit()

if __name__ == "__main__":
    take_screenshots()

