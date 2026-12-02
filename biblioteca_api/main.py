from fastapi import FastAPI

app = FastAPI()

@app.get("/")
async def get_root():
    return {"message": "Hello World"}

@app.post("/items/")
async def create_item(item: dict):
    return {"item": item}