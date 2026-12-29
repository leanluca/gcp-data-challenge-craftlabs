import csv
import io
import os

from flask import Flask, request
from google.api_core.exceptions import NotFound
from google.cloud import storage

from validator import validate

app = Flask(__name__)
client = storage.Client()

def upload(bucket_name, name, rows):
    if not rows:
        return
    buffer = io.StringIO()
    writer = csv.DictWriter(buffer, fieldnames=[k for k in rows[0] if k], extrasaction="ignore")
    writer.writeheader()
    writer.writerows(rows)
    client.bucket(bucket_name).blob(name).upload_from_string(buffer.getvalue(), content_type="text/csv")

@app.post("/")
def handle_event():
    attributes = request.get_json()["message"]["attributes"]
    name = attributes["objectId"]
    if not name.endswith(".csv"):
        return "", 204
    source = client.bucket(attributes["bucketId"])
    blob = source.blob(name)
    try:
        text = blob.download_as_text(encoding="utf-8-sig")
        valid, rejected = validate(io.StringIO(text, newline=""))
    except NotFound:
        return "", 204  # already processed
    except ValueError:  # bad encoding or missing columns
        source.copy_blob(blob, client.bucket(os.environ["REJECTED_BUCKET"]), name)
        blob.delete()
        return "", 204
    upload(os.environ["PROCESSED_BUCKET"], name, valid)
    upload(os.environ["REJECTED_BUCKET"], name, rejected)
    blob.delete()  # only after both outputs are saved
    print(f"{name}: valid={len(valid)} rejected={len(rejected)}")
    return "", 204