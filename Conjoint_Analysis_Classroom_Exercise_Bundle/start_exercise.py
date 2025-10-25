#!/usr/bin/env python3
"""
Simple HTTP Server to Run the Conjoint Analysis Classroom Exercise
Run this script to serve the HTML files locally for classroom use.
"""

import http.server
import socketserver
import webbrowser
import os
import sys

def start_server(port=8080):
    """Start a simple HTTP server to serve the HTML files"""
    
    # Change to the directory containing this script
    os.chdir(os.path.dirname(os.path.abspath(__file__)))
    
    # Set up the HTTP server
    handler = http.server.SimpleHTTPRequestHandler
    
    try:
        with socketserver.TCPServer(("", port), handler) as httpd:
            print(f"🚀 Conjoint Analysis Classroom Exercise Server")
            print(f"📱 Serving at: http://localhost:{port}")
            print(f"📋 Student Survey: http://localhost:{port}/HTML_Apps/student_survey.html")
            print(f"📊 Instructor Dashboard: http://localhost:{port}/HTML_Apps/instructor_dashboard.html")
            print(f"")
            print(f"🎯 Instructions:")
            print(f"   1. Share the Student Survey URL with your class")
            print(f"   2. Open the Instructor Dashboard to view results")
            print(f"   3. Press Ctrl+C to stop the server")
            print(f"")
            
            # Try to open the instructor dashboard automatically
            try:
                webbrowser.open(f"http://localhost:{port}/HTML_Apps/instructor_dashboard.html")
                print(f"✅ Opened instructor dashboard in your default browser")
            except:
                print(f"ℹ️  Please manually open the instructor dashboard URL above")
            
            print(f"🔄 Server running... (Press Ctrl+C to stop)")
            httpd.serve_forever()
            
    except KeyboardInterrupt:
        print(f"\n🛑 Server stopped by user")
    except OSError as e:
        if "Address already in use" in str(e):
            print(f"❌ Port {port} is already in use. Try a different port:")
            print(f"   python start_exercise.py {port + 1}")
        else:
            print(f"❌ Error starting server: {e}")

if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
    start_server(port)
