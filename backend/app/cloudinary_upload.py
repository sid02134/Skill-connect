"""
SkillConnect — Cloudinary Upload Utility

Configures the Cloudinary SDK and provides a reusable upload function.
Images are uploaded to the 'skillconnect/profiles' folder with auto-format
and quality optimization.
"""

import cloudinary
import cloudinary.uploader
from fastapi import HTTPException, UploadFile

from app.config import settings

# ── Allowed image types ──────────────────────────────────────
ALLOWED_TYPES = {"image/jpeg", "image/png", "image/webp"}
MAX_FILE_SIZE = 5 * 1024 * 1024  # 5 MB


def _configure_cloudinary():
    """Initialize Cloudinary SDK with credentials from settings."""
    cloudinary.config(
        cloud_name=settings.CLOUDINARY_CLOUD_NAME,
        api_key=settings.CLOUDINARY_API_KEY,
        api_secret=settings.CLOUDINARY_API_SECRET,
        secure=True,
    )


def upload_image(file: UploadFile, folder: str = "skillconnect/profiles") -> dict:
    """
    Upload an image file to Cloudinary.

    Args:
        file: The uploaded file from the request.
        folder: Cloudinary folder to store the image in.

    Returns:
        dict with 'url' (optimized) and 'public_id' keys.

    Raises:
        HTTPException 400 if file type is invalid or file is too large.
        HTTPException 500 if Cloudinary upload fails.
    """

    # Validate file type
    if file.content_type not in ALLOWED_TYPES:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid file type '{file.content_type}'. Allowed: JPEG, PNG, WebP",
        )

    # Read file content and validate size
    contents = file.file.read()
    if len(contents) > MAX_FILE_SIZE:
        raise HTTPException(
            status_code=400,
            detail=f"File too large. Maximum size is {MAX_FILE_SIZE // (1024 * 1024)} MB",
        )

    # Reset file pointer after reading
    file.file.seek(0)

    # Configure Cloudinary before upload
    _configure_cloudinary()

    try:
        result = cloudinary.uploader.upload(
            file.file,
            folder=folder,
            resource_type="image",
            transformation=[
                {"width": 500, "height": 500, "crop": "fill", "gravity": "face"},
                {"quality": "auto", "fetch_format": "auto"},
            ],
            overwrite=True,
        )
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Image upload failed: {str(e)}",
        )

    return {
        "url": result["secure_url"],
        "public_id": result["public_id"],
    }


def delete_image(public_id: str) -> bool:
    """
    Delete an image from Cloudinary by its public_id.

    Returns True if the image was deleted successfully.
    """
    _configure_cloudinary()

    try:
        result = cloudinary.uploader.destroy(public_id)
        return result.get("result") == "ok"
    except Exception:
        return False
