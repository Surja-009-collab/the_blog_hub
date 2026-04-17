package com.thebloghub.util;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;

public class EmailUtil {

    	final String fromEmail = "srima45678@gmail.com";
        final String password = "aeksmbbdgvbafyym";

        // ── SMTP config (shared) ──────────────────────────────────────────
        private static Session buildSession() {
            Properties props = new Properties();
            props.put("mail.smtp.host",            "smtp.gmail.com");
            props.put("mail.smtp.port",            "587");
            props.put("mail.smtp.auth",            "true");
            props.put("mail.smtp.starttls.enable", "true");
     
            return Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication("srima45678@gmail.com","aeksmbbdgvbafyym");
                }
            });
        }
     
        // ── EXISTING: Email verification link ────────────────────────────
        public static void sendVerificationEmail(String toEmail, String token) {
            String link = "http://localhost:8084/the_bloghub/verify?token=" + token;
     
            try {
                Message message = new MimeMessage(buildSession());
                message.setFrom(new InternetAddress("srima45678@gmail.com"));
                message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
                message.setSubject("Verify Your Account - The Blog Hub");
                message.setText("Click to verify your account:\n\n" + link
                        + "\n\nThis link is valid for 24 hours.");
                Transport.send(message);
                System.out.println("Verification email sent to: " + toEmail);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
     
        // ── NEW: OTP email for forgot-password ───────────────────────────
        /**
         * Sends a nicely formatted OTP email.
         *
         * @param toEmail   Recipient's email address
         * @param otp       6-digit OTP string
         * @param userName  Recipient's full name (used in greeting)
         */
        public static void sendOtpEmail(String toEmail, String otp, String userName) throws Exception {
            String displayName = (userName != null && !userName.trim().isEmpty()) ? userName : "User";
     
            String subject = "Your OTP for Password Reset - The Blog Hub";
     
            // HTML email body
            String htmlBody =
                "<!DOCTYPE html>" +
                "<html><head><meta charset='UTF-8'></head><body>" +
                "<div style='font-family: Merriweather, Georgia, serif; max-width:500px; margin:auto;" +
                "     background:#ffffff; border-radius:16px; overflow:hidden;" +
                "     box-shadow:0 4px 20px rgba(59,130,246,0.12);'>" +
     
                "  <div style='background:#3B82F6; padding:30px; text-align:center;'>" +
                "    <h1 style='color:white; margin:0; font-size:22px; letter-spacing:1px;'>" +
                "      The Blog Hub" +
                "    </h1>" +
                "    <p style='color:rgba(255,255,255,0.85); margin:6px 0 0; font-size:13px;'>" +
                "      Password Reset Request" +
                "    </p>" +
                "  </div>" +
     
                "  <div style='padding:35px 40px;'>" +
                "    <p style='color:#374151; font-size:15px; margin-bottom:8px;'>" +
                "      Hi <strong>" + escapeHtml(displayName) + "</strong>," +
                "    </p>" +
                "    <p style='color:#6B7280; font-size:14px; line-height:1.6;'>" +
                "      We received a request to reset your password. " +
                "      Use the OTP below to proceed. It is valid for <strong>10 minutes</strong>." +
                "    </p>" +
     
                "    <div style='background:#EFF6FF; border:2px dashed #3B82F6;" +
                "                border-radius:12px; padding:24px; text-align:center; margin:28px 0;'>" +
                "      <p style='color:#6B7280; font-size:12px; margin:0 0 8px; letter-spacing:2px;" +
                "                 text-transform:uppercase;'>Your OTP Code</p>" +
                "      <p style='color:#1D4ED8; font-size:38px; font-weight:700; letter-spacing:10px;" +
                "                 margin:0; font-family:monospace;'>" + otp + "</p>" +
                "    </div>" +
     
                "    <p style='color:#9CA3AF; font-size:12px; line-height:1.6; border-top:1px solid #F3F4F6;" +
                "               padding-top:20px; margin-top:10px;'>" +
                "      If you did not request this, please ignore this email. " +
                "      Your account will remain secure." +
                "      <br><br>" +
                "      <strong>Note:</strong> You can generate OTP a maximum of <strong>3 times</strong>. " +
                "      Exceeding this will lock your reset requests for <strong>24 hours</strong>." +
                "    </p>" +
                "  </div>" +
     
                "  <div style='background:#F9FAFB; padding:16px; text-align:center;'>" +
                "    <p style='color:#D1D5DB; font-size:11px; margin:0;'>" +
                "      © 2025 The Blog Hub · All rights reserved" +
                "    </p>" +
                "  </div>" +
     
                "</div></body></html>";
     
            // Build MIME message with HTML body
            Message message = new MimeMessage(buildSession());
            message.setFrom(new InternetAddress("srima45678@gmail.com", "The Blog Hub"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject(subject);
     
            // HTML part
            MimeBodyPart htmlPart = new MimeBodyPart();
            htmlPart.setContent(htmlBody, "text/html; charset=UTF-8");
     
            // Fallback plain-text part
            MimeBodyPart textPart = new MimeBodyPart();
            textPart.setText("Hi " + displayName + ",\n\n"
                    + "Your OTP for password reset is: " + otp + "\n\n"
                    + "This OTP is valid for 10 minutes.\n\n"
                    + "If you did not request this, please ignore this email.\n\n"
                    + "— The Blog Hub Team");
     
            Multipart multipart = new MimeMultipart("alternative");
            multipart.addBodyPart(textPart);  // plain text first (fallback)
            multipart.addBodyPart(htmlPart);  // HTML preferred
     
            message.setContent(multipart);
            Transport.send(message);
     
            System.out.println("OTP email sent to: " + toEmail + " | OTP: " + otp);
        }
     
        // ── HTML escape helper ────────────────────────────────────────────
        private static String escapeHtml(String text) {
            if (text == null) return "";
            return text.replace("&", "&amp;")
                       .replace("<", "&lt;")
                       .replace(">", "&gt;")
                       .replace("\"", "&quot;");
        }
        
        public static void sendReplyEmail(String toEmail, String userName, 
                String subject, String reply) throws Exception {
String displayName = (userName != null && !userName.trim().isEmpty()) ? userName : "User";

String htmlBody =
"<!DOCTYPE html><html><head><meta charset='UTF-8'></head><body>" +
"<div style='font-family:Segoe UI,Arial,sans-serif;max-width:560px;margin:auto;" +
"background:#fff;border-radius:16px;overflow:hidden;border:1px solid #e2e8f0;'>" +

"<div style='background:linear-gradient(135deg,#6366f1,#8b5cf6);padding:32px;text-align:center;'>" +
"<h1 style='color:white;margin:0;font-size:22px;letter-spacing:0.5px;'>The Blog Hub</h1>" +
"<p style='color:rgba(255,255,255,0.85);margin:6px 0 0;font-size:13px;'>Reply to Your Inquiry</p>" +
"</div>" +

"<div style='padding:36px 40px;'>" +
"<p style='color:#374151;font-size:15px;margin-bottom:6px;'>Hi <strong>" + escapeHtml(displayName) + "</strong>,</p>" +
"<p style='color:#6b7280;font-size:14px;line-height:1.6;margin-bottom:24px;'>" +
"Our admin has replied to your inquiry regarding: <strong>" + escapeHtml(subject) + "</strong></p>" +

"<div style='background:#f8fafc;border-left:4px solid #6366f1;border-radius:0 12px 12px 0;" +
"padding:20px 24px;margin-bottom:28px;'>" +
"<p style='color:#475569;font-size:13px;margin:0 0 6px;font-weight:600;text-transform:uppercase;" +
"letter-spacing:1px;'>Admin Reply</p>" +
"<p style='color:#1e293b;font-size:15px;line-height:1.7;margin:0;white-space:pre-wrap;'>" 
+ escapeHtml(reply) + "</p>" +
"</div>" +

"<p style='color:#94a3b8;font-size:12px;border-top:1px solid #f1f5f9;padding-top:20px;line-height:1.6;'>" +
"This is an automated reply from The Blog Hub. Please do not reply directly to this email." +
"</p></div>" +

"<div style='background:#f8fafc;padding:16px;text-align:center;'>" +
"<p style='color:#cbd5e1;font-size:11px;margin:0;'>© 2025 The Blog Hub · All rights reserved</p>" +
"</div></div></body></html>";

Message message = new MimeMessage(buildSession());
message.setFrom(new InternetAddress("srima45678@gmail.com", "The Blog Hub"));
message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
message.setSubject("Re: " + subject + " — The Blog Hub");

MimeBodyPart htmlPart = new MimeBodyPart();
htmlPart.setContent(htmlBody, "text/html; charset=UTF-8");

MimeBodyPart textPart = new MimeBodyPart();
textPart.setText("Hi " + displayName + ",\n\nAdmin replied to your inquiry '" 
+ subject + "':\n\n" + reply + "\n\n— The Blog Hub Team");

Multipart multipart = new MimeMultipart("alternative");
multipart.addBodyPart(textPart);
multipart.addBodyPart(htmlPart);
message.setContent(multipart);
Transport.send(message);
}
    }