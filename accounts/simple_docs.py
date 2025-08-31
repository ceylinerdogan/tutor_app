from django.http import HttpResponse
from django.template import Template, Context

def api_docs_view(request):
    """Simple HTML API documentation"""
    
    html_template = """
    <!DOCTYPE html>
    <html>
    <head>
        <title>Tutoring MVP API Documentation</title>
        <style>
            body { font-family: Arial, sans-serif; margin: 40px; background: #f5f5f5; }
            .container { max-width: 1200px; margin: 0 auto; background: white; padding: 30px; border-radius: 8px; }
            h1 { color: #2c3e50; border-bottom: 3px solid #3498db; padding-bottom: 10px; }
            h2 { color: #27ae60; margin-top: 30px; }
            h3 { color: #8e44ad; }
            .endpoint { background: #ecf0f1; padding: 15px; margin: 10px 0; border-radius: 5px; }
            .method { background: #3498db; color: white; padding: 4px 8px; border-radius: 3px; font-weight: bold; }
            .method.post { background: #27ae60; }
            .method.patch { background: #f39c12; }
            .url { font-family: monospace; background: #34495e; color: white; padding: 4px 8px; border-radius: 3px; }
            .credentials { background: #e8f4fd; padding: 15px; border-left: 4px solid #3498db; margin: 20px 0; }
            .test-section { background: #fff3cd; padding: 15px; border-left: 4px solid #ffc107; margin: 20px 0; }
            code { background: #f8f9fa; padding: 2px 4px; border-radius: 3px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>🎓 Tutoring MVP API Documentation</h1>
            
            <div class="credentials">
                <h3>🔑 Test Credentials</h3>
                <p><strong>Students:</strong></p>
                <ul>
                    <li><code>david_student</code> / <code>studentpass123</code></li>
                    <li><code>emma_student</code> / <code>studentpass123</code></li>
                </ul>
                <p><strong>Tutors:</strong></p>
                <ul>
                    <li><code>alice_math</code> / <code>tutorpass123</code> (Mathematics)</li>
                    <li><code>bob_physics</code> / <code>tutorpass123</code> (Physics + Math)</li>
                    <li><code>carol_cs</code> / <code>tutorpass123</code> (Computer Science + Math)</li>
                </ul>
            </div>

            <h2>📡 API Endpoints</h2>

            <div class="endpoint">
                <h3><span class="method post">POST</span> <span class="url">/api/login/</span></h3>
                <p><strong>Description:</strong> Login and get access token</p>
                <p><strong>Body:</strong></p>
                <pre>{
  "username": "david_student",
  "password": "studentpass123"
}</pre>
                <p><strong>Response:</strong> Returns access token, refresh token, and user info</p>
            </div>

            <div class="endpoint">
                <h3><span class="method">GET</span> <span class="url">/api/subjects/</span></h3>
                <p><strong>Description:</strong> List all available subjects</p>
                <p><strong>Headers:</strong> <code>Authorization: Bearer &lt;access_token&gt;</code></p>
                <p><strong>Response:</strong> Paginated list of subjects (Math, Physics, Computer Science)</p>
            </div>

            <div class="endpoint">
                <h3><span class="method">GET</span> <span class="url">/api/tutors/</span></h3>
                <p><strong>Description:</strong> List all tutors with their specializations</p>
                <p><strong>Headers:</strong> <code>Authorization: Bearer &lt;access_token&gt;</code></p>
                <p><strong>Query Parameters:</strong></p>
                <ul>
                    <li><code>?search=math</code> - Search tutors by name or bio</li>
                    <li><code>?limit=10</code> - Limit results</li>
                </ul>
                <p><strong>Response:</strong> List of tutors with profiles, ratings, and subjects</p>
            </div>

            <div class="endpoint">
                <h3><span class="method">GET</span> <span class="url">/api/lesson-requests/</span></h3>
                <p><strong>Description:</strong> List lesson requests (filtered by user role)</p>
                <p><strong>Headers:</strong> <code>Authorization: Bearer &lt;access_token&gt;</code></p>
                <p><strong>Note:</strong> Students see their requests, tutors see requests for them</p>
            </div>

            <div class="endpoint">
                <h3><span class="method post">POST</span> <span class="url">/api/lesson-requests/</span></h3>
                <p><strong>Description:</strong> Create new lesson request (Students only)</p>
                <p><strong>Headers:</strong> <code>Authorization: Bearer &lt;student_access_token&gt;</code></p>
                <p><strong>Body:</strong></p>
                <pre>{
  "tutor_id": 1,
  "subject_id": 1,
  "start_time": "2024-12-01T14:00:00Z",
  "duration_minutes": 60
}</pre>
            </div>

            <div class="test-section">
                <h3>🧪 Quick Test with curl</h3>
                <p><strong>1. Login:</strong></p>
                <pre>curl -X POST http://localhost:8000/api/login/ \\
  -H "Content-Type: application/json" \\
  -d '{"username": "david_student", "password": "studentpass123"}'</pre>
                
                <p><strong>2. List subjects (use token from step 1):</strong></p>
                <pre>curl -X GET http://localhost:8000/api/subjects/ \\
  -H "Authorization: Bearer &lt;your_access_token&gt;"</pre>
                
                <p><strong>3. List tutors:</strong></p>
                <pre>curl -X GET http://localhost:8000/api/tutors/ \\
  -H "Authorization: Bearer &lt;your_access_token&gt;"</pre>
            </div>

            <h2>🔧 Authentication</h2>
            <p>All endpoints except <code>/api/login/</code> require authentication.</p>
            <p>Include in headers: <code>Authorization: Bearer &lt;access_token&gt;</code></p>

            <h2>🎯 Role-Based Access</h2>
            <ul>
                <li><strong>Students:</strong> Can create lesson requests, view their requests</li>
                <li><strong>Tutors:</strong> Can view requests for them, approve/reject requests</li>
                <li><strong>All users:</strong> Can view subjects and tutors</li>
            </ul>

            <div style="margin-top: 40px; padding: 20px; background: #e8f5e8; border-radius: 5px;">
                <h3>✅ Server Status: Running</h3>
                <p>Your Django server is running successfully at <strong>http://localhost:8000</strong></p>
                <p>API base URL: <strong>http://localhost:8000/api/</strong></p>
            </div>
        </div>
    </body>
    </html>
    """
    
    return HttpResponse(html_template)
