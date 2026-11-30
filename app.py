import json
import os


def handler(event, context):
    path = event.get("rawPath", "/")
    status = 200 if path in ("/", "/health") else 404
    body = {"status": "ok", "commit": os.environ.get("COMMIT_SHA", "local")} if status == 200 else {"status": "not found"}
    return {"statusCode": status, "headers": {"content-type": "application/json"}, "body": json.dumps(body)}
