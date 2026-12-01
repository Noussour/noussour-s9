from flask import Flask
import redis
import os

app = Flask(__name__)

student = os.getenv("STUDENT_NAME", "Unknown Student")

cache = redis.Redis(host="redis", port=6379, decode_responses=True)

@app.route("/")
def home():
    count = cache.incr("visits")
    return f"Hello {student}! This page has been visited {count} times."

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
