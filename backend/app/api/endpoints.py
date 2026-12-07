from fastapi import APIRouter, File, HTTPException, UploadFile
from app.schemas.payload import (
    AnalysisResponse,
    ChatAdvisorRequest,
    ChatAdvisorResponse,
)
from app.services.csv_parser import DataQualityError
from app.services.gemini_service import (
    get_advisor_chat_reply,
    get_procurement_advice,
)
from app.services.ml_pipeline import run_pos_forecast_pipeline

router = APIRouter()
ALLOWED_EXTENSIONS = (".csv", ".xlsx", ".xls")


@router.post("/analyze-pos", response_model=AnalysisResponse)
async def analyze_pos_csv(file: UploadFile = File(...)):
    if not file.filename or not file.filename.lower().endswith(ALLOWED_EXTENSIONS):
        raise HTTPException(
            status_code=400,
            detail="Format berkas harus berupa .csv, .xlsx, atau .xls",
        )

    file_bytes = await file.read()
    if not file_bytes:
        raise HTTPException(status_code=400, detail="Berkas POS yang diunggah kosong.")

    try:
        ml_result = run_pos_forecast_pipeline(file_bytes, file.filename)
    except DataQualityError as dq_err:
        raise HTTPException(status_code=400, detail=str(dq_err))
    except Exception as exc:
        raise HTTPException(
            status_code=400,
            detail=f"Gagal memproses struktur berkas POS: {str(exc)}",
        )

    business_context = {
        "total_omset_periode": ml_result["total_omset_periode"],
        "total_laba_bersih": ml_result["total_laba_bersih"],
        "top_menu": ml_result["top_menu"],
    }

    ai_advice = await get_procurement_advice(
        ml_result["prediksi_kebutuhan_bahan"],
        business_context=business_context,
    )

    return {
        "status": "success",
        **ml_result,
        "rekomendasi_ai": ai_advice,
    }


@router.post("/chat-advisor", response_model=ChatAdvisorResponse)
async def chat_with_advisor(payload: ChatAdvisorRequest):
    reply = await get_advisor_chat_reply(
        pertanyaan=payload.pertanyaan,
        konteks_analisis=payload.konteks_analisis,
    )
    return {
        "status": "success",
        "mode_sumber": reply["mode_sumber"],
        "jawaban": reply["jawaban"],
    }