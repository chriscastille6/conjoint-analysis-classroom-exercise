#!/usr/bin/env python3
"""
Simple OSF Upload Script
Uploads key files to the existing OSF project
"""

import os
import sys
import requests
import json

# OSF Configuration
OSF_TOKEN = '6JbUiZXcGz64fKrJutKKPH1DAsGF11PBEENLEzM8RCQxiHECiURjgmKtMiMzdGNkLw2t5u'
PROJECT_ID = 'j9ghr'
BASE_URL = 'https://api.osf.io/v2/'

def upload_file_simple(file_path, remote_name=None):
    """Simple file upload using direct OSF API"""
    if not os.path.exists(file_path):
        print(f"File not found: {file_path}")
        return False
    
    if remote_name is None:
        remote_name = os.path.basename(file_path)
    
    headers = {
        'Authorization': f'Bearer {OSF_TOKEN}',
        'Content-Type': 'application/json'
    }
    
    # Get upload URL
    storage_url = f"{BASE_URL}/nodes/{PROJECT_ID}/files/osfstorage/"
    response = requests.get(storage_url, headers=headers)
    
    if response.status_code != 200:
        print(f"Error getting storage URL: {response.status_code}")
        print(response.text)
        return False
    
    try:
        storage_data = response.json()
        upload_link = storage_data["data"][0]["links"]["upload"]
    except (KeyError, IndexError) as e:
        print(f"Error parsing storage response: {e}")
        print(f"Response: {response.text}")
        return False
    
    # Upload file
    with open(file_path, 'rb') as f:
        upload_url = f"{upload_link}?name={remote_name}"
        upload_response = requests.put(
            upload_url,
            data=f,
            headers={"Authorization": f"Bearer {OSF_TOKEN}"}
        )
        
        if upload_response.status_code in [200, 201]:
            print(f"✓ Uploaded: {remote_name}")
            return True
        else:
            print(f"✗ Upload failed for {remote_name}: {upload_response.status_code}")
            print(upload_response.text)
            return False

def main():
    print(f"Uploading files to OSF project: {PROJECT_ID}")
    print(f"Project URL: https://osf.io/{PROJECT_ID}/")
    
    # Files to upload
    files = [
        ("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports/UPDATED_OSF_HYPOTHESES.md", "Updated_Hypotheses.md"),
        ("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports/FINAL_IMPLEMENTATION_REPORT.md", "Implementation_Report.md"),
        ("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/Gmail_Safe_Bundle_Oct2025/HTML_Apps/student_survey.html", "student_survey.html"),
        ("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/Gmail_Safe_Bundle_Oct2025/HTML_Apps/instructor_dashboard.html", "instructor_dashboard.html"),
        ("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/validate_options.R", "validate_options.R"),
        ("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/baseline.yml", "baseline.yml")
    ]
    
    uploaded_count = 0
    for local_path, remote_name in files:
        print(f"Uploading: {remote_name}")
        if upload_file_simple(local_path, remote_name):
            uploaded_count += 1
    
    print(f"\nUpload complete!")
    print(f"Files uploaded: {uploaded_count}/{len(files)}")
    print(f"Project URL: https://osf.io/{PROJECT_ID}/")

if __name__ == "__main__":
    main()
