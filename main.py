from fastapi import FastAPI, UploadFile, File
app=FastAPI(title="ROADGUARD AI Detection")
@app.get("/health")
def health(): return {"status":"UP","model_loaded":False,"message":"Connect trained YOLO weights"}
@app.post("/detect")
async def detect(file:UploadFile=File(...)):
    # TODO: image validation + YOLO inference + confidence/severity calibration
    return {"filename":file.filename,"detections":[],"severity":"UNKNOWN","model":"placeholder"}
