#!/usr/bin/env python3
"""
OSF Project Creation and Upload Script
Creates OSF project and uploads updated hypotheses for conjoint analysis exercise
"""

import os
import sys
import json
from pathlib import Path

# Add the helpers directory to Python path
sys.path.append('/Users/ccastille/Documents/GitHub/Open Science Agents/python/helpers')

try:
    from osf_utils import OSFClient
except ImportError as e:
    print(f"Error importing OSF utilities: {e}")
    print("Make sure you're in the correct directory and OSF utilities are available")
    sys.exit(1)

def main():
    # Check for OSF token
    token = os.getenv("OSF_PAT")
    if not token:
        print("Error: OSF_PAT environment variable not set")
        print("Please set your OSF personal access token:")
        print("export OSF_PAT='your_token_here'")
        print("\nTo get a token:")
        print("1. Go to https://osf.io/settings/tokens/")
        print("2. Create a new token with 'osf.full_write' scope")
        print("3. Copy the token and set it as OSF_PAT")
        return
    
    # Initialize OSF client
    try:
        client = OSFClient(token)
        print("✓ OSF client initialized successfully")
    except Exception as e:
        print(f"Error initializing OSF client: {e}")
        return
    
    # Project details
    project_title = "Total Rewards Optimization: A Conjoint Analysis Classroom Exercise"
    project_description = """Open educational resource using conjoint analysis to teach graduate students about total rewards optimization, employee preferences, and labor economics applications. 

Features:
- Interactive student survey with 8 choice tasks
- Real-time instructor analytics dashboard  
- Loss aversion measurement scale
- Comprehensive validation and reporting tools
- IRB-approved classroom exercise materials

This project investigates how individual differences in loss aversion influence compensation package preferences in conjoint analysis tasks."""
    
    # Create OSF project
    print(f"\nCreating OSF project: {project_title}")
    try:
        project = client.create_project(
            title=project_title,
            description=project_description,
            public=False,  # Start private, make public after review
            category="project"
        )
        
        project_id = project["data"]["id"]
        project_url = f"https://osf.io/{project_id}/"
        
        print(f"✓ Project created successfully!")
        print(f"  Project ID: {project_id}")
        print(f"  Project URL: {project_url}")
        
        # Save project info
        project_info = {
            "project_id": project_id,
            "project_url": project_url,
            "title": project_title,
            "description": project_description,
            "created_at": project["data"]["attributes"]["date_created"]
        }
        
        with open("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports/osf_project_info.json", "w") as f:
            json.dump(project_info, f, indent=2)
        
        print(f"✓ Project info saved to artifacts/reports/osf_project_info.json")
        
    except Exception as e:
        print(f"Error creating project: {e}")
        return
    
    # Upload key files
    files_to_upload = [
        {
            "local_path": "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports/UPDATED_OSF_HYPOTHESES.md",
            "remote_name": "Updated_Hypotheses.md",
            "description": "Updated hypotheses for OSF registration with loss aversion and sex differences"
        },
        {
            "local_path": "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports/FINAL_IMPLEMENTATION_REPORT.md", 
            "remote_name": "Implementation_Report.md",
            "description": "Complete implementation report with validation results"
        },
        {
            "local_path": "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/Gmail_Safe_Bundle_Oct2025/HTML_Apps/student_survey.html",
            "remote_name": "student_survey.html",
            "description": "Interactive student survey with conjoint analysis tasks and loss aversion scale"
        },
        {
            "local_path": "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/Gmail_Safe_Bundle_Oct2025/HTML_Apps/instructor_dashboard.html",
            "remote_name": "instructor_dashboard.html", 
            "description": "Real-time instructor analytics dashboard"
        },
        {
            "local_path": "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/validate_options.R",
            "remote_name": "validate_options.R",
            "description": "R script for validating all choice options and compensation totals"
        },
        {
            "local_path": "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/baseline.yml",
            "remote_name": "baseline.yml",
            "description": "Canonical baseline configuration for compensation components"
        }
    ]
    
    print(f"\nUploading {len(files_to_upload)} files to OSF project...")
    
    uploaded_files = []
    for file_info in files_to_upload:
        local_path = file_info["local_path"]
        remote_name = file_info["remote_name"]
        description = file_info["description"]
        
        if not os.path.exists(local_path):
            print(f"⚠ Warning: File not found: {local_path}")
            continue
            
        try:
            print(f"  Uploading: {remote_name}")
            result = client.upload_file(project_id, local_path, remote_name)
            uploaded_files.append({
                "local_path": local_path,
                "remote_name": remote_name,
                "description": description,
                "upload_result": result
            })
            print(f"    ✓ Uploaded successfully")
            
        except Exception as e:
            print(f"    ✗ Error uploading {remote_name}: {e}")
    
    # Save upload log
    upload_log = {
        "project_id": project_id,
        "uploaded_files": uploaded_files,
        "upload_timestamp": str(Path().cwd())
    }
    
    with open("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports/osf_upload_log.json", "w") as f:
        json.dump(upload_log, f, indent=2)
    
    print(f"\n✓ Upload complete!")
    print(f"  Files uploaded: {len(uploaded_files)}")
    print(f"  Upload log saved to artifacts/reports/osf_upload_log.json")
    
    # Update config file with project ID
    config_path = "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml"
    if os.path.exists(config_path):
        print(f"\nUpdating config file with OSF project ID...")
        with open(config_path, "r") as f:
            config_content = f.read()
        
        # Replace empty osf_project with actual project ID
        updated_config = config_content.replace('osf_project: ""', f'osf_project: "{project_id}"')
        
        with open(config_path, "w") as f:
            f.write(updated_config)
        
        print(f"✓ Config file updated with project ID: {project_id}")
    
    print(f"\n🎉 OSF project setup complete!")
    print(f"Project URL: {project_url}")
    print(f"\nNext steps:")
    print(f"1. Review uploaded files at {project_url}")
    print(f"2. Add project description and tags")
    print(f"3. Set license to CC-BY-4.0")
    print(f"4. Make project public when ready")
    print(f"5. Generate DOI for citation")

if __name__ == "__main__":
    main()
