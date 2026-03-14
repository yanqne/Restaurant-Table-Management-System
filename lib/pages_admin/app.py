import base64
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.application import MIMEApplication
from email.mime.text import MIMEText

from flask import Flask, request, jsonify
import firebase_admin
from firebase_admin import credentials, auth

# Khởi tạo Firebase Admin
cred = credentials.Certificate("lib/pages_admin/serviceAccountKey.json")
firebase_admin.initialize_app(cred)

# Gmail account (App Password)
GMAIL_USER = "buitantai2704@gmail.com"
GMAIL_APP_PASSWORD = "cdym ojqr ipwf eqkx"

app = Flask(__name__)

# --- Xóa user ---
@app.route("/delete_user", methods=["POST"])
def delete_user():
    try:
        data = request.get_json()
        uid = data.get("uid")
        if not uid:
            return jsonify({"success": False, "error": "Missing uid"}), 400
        auth.delete_user(uid)
        return jsonify({"success": True, "message": f"User {uid} deleted successfully"})
    except Exception as e:
        return jsonify({"success": False, "error": str(e)}), 500

# --- Gửi hóa đơn PDF ---
@app.route("/send_invoice", methods=["POST"])
def send_invoice():
    try:
        data = request.get_json()
        print("Received data:", data)  # debug xem request có gì

        id_token = data.get("idToken")
        invoice_id = data.get("invoiceId")
        pdf_base64 = data.get("pdfBase64")

        if not (id_token and invoice_id and pdf_base64):
            print("Missing parameters!")
            return jsonify({"success": False, "error": "Missing parameters"}), 400

        # Xác thực user Firebase
        try:
            decoded_token = auth.verify_id_token(id_token)
            print("Decoded token:", decoded_token)
        except Exception as e:
            print("Firebase token verification failed:", e)
            return jsonify({"success": False, "error": f"Invalid token: {str(e)}"}), 401

        user_email = decoded_token.get("email")
        if not user_email:
            print("User email not found in token!")
            return jsonify({"success": False, "error": "User email not found"}), 400

        # Decode PDF
        try:
            pdf_bytes = base64.b64decode(pdf_base64)
            print("PDF bytes length:", len(pdf_bytes))
        except Exception as e:
            print("Failed to decode PDF:", e)
            return jsonify({"success": False, "error": f"PDF decode failed: {str(e)}"}), 400

        # Tạo email
        try:
            msg = MIMEMultipart()
            msg["From"] = GMAIL_USER
            msg["To"] = user_email
            msg["Subject"] = f"Hóa đơn #{invoice_id}"
            msg.attach(MIMEText("Cảm ơn bạn đã mua hàng. Hóa đơn được đính kèm.", "plain"))

            attachment = MIMEApplication(pdf_bytes, _subtype="pdf")
            attachment.add_header('Content-Disposition', 'attachment', filename=f"invoice-{invoice_id}.pdf")
            msg.attach(attachment)
        except Exception as e:
            print("Failed to create email message:", e)
            return jsonify({"success": False, "error": f"Email creation failed: {str(e)}"}), 500

        # Gửi mail
        try:
            with smtplib.SMTP_SSL("smtp.gmail.com", 465) as server:
                server.login(GMAIL_USER, GMAIL_APP_PASSWORD)
                server.send_message(msg)
                print(f"Invoice email sent to {user_email}")
        except Exception as e:
            print("Failed to send email:", e)
            return jsonify({"success": False, "error": f"Email sending failed: {str(e)}"}), 500

        return jsonify({"success": True, "message": "Invoice sent successfully"})

    except Exception as e:
        print("Unhandled exception in send_invoice:", e)
        return jsonify({"success": False, "error": str(e)}), 500



if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
