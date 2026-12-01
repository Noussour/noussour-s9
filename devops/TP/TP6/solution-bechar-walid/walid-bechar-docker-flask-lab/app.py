from flask import Flask
import os

app = Flask(__name__)

@app.route("/")
def home():
    student = os.getenv("STUDENT_NAME", "Unknown Student")
    return f"Hello from {student}'s Dockerized Flask application!"

@app.route("/info")
def info():
    return f"Application running in container: {os.getenv('APP_ENV', 'not specified')}"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
