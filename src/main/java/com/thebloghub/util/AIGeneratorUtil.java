package com.thebloghub.util;

import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;

/**
 * ══════════════════════════════════════════════════════════════════════
 * AIGeneratorUtil.java — Groq API (FREE, Ultra Fast)
 * ══════════════════════════════════════════════════════════════════════
 *
 * WHY GROQ?
 * ✅ 100% FREE — no credit card required
 * ✅ Ultra fast (fastest inference available — LPU hardware)
 * ✅ 14,400 requests/day free tier
 * ✅ 30 requests/minute
 *
 * HOW TO GET YOUR FREE GROQ API KEY:
 * 1. Go to https://console.groq.com
 * 2. Sign up with Google or GitHub (no credit card needed)
 * 3. Click "API Keys" in the left sidebar
 * 4. Click "Create API Key" → copy the key
 * 5. Set environment variable: GROQ_API_KEY=gsk_your_key_here
 *
 * MODELS AVAILABLE ON GROQ (all free):
 * - llama-3.1-8b-instant → fast, lightweight ← DEFAULT
 * - llama-3.3-70b-versatile → smarter, slightly slower
 * - qwen/qwen3-32b → great for content writing
 * ══════════════════════════════════════════════════════════════════════
 */
public class AIGeneratorUtil {

    // ── Groq API config ───────────────────────────────────────────────────────
    private static final String API_URL = "https://api.groq.com/openai/v1/chat/completions";

    // Switched to 70b for richer, more detailed content (still free on Groq)
    private static final String MODEL = "llama-3.3-70b-versatile";

    private static final String API_KEY;

    static {
        String key = System.getenv("GROQ_API_KEY");
        // ⚠ Never hardcode your API key here. Set the GROQ_API_KEY environment
        // variable.
        // Get your free key at: https://console.groq.com
        API_KEY = (key != null && !key.isEmpty()) ? key : "";
    }

    // ════════════════════════════════════════════════════════════════════
    // PUBLIC METHODS
    // ════════════════════════════════════════════════════════════════════

    public static String generateTitle(String topic, String type) {
        return callApi(buildTitlePrompt(topic, type), 80);
    }

    public static String generateDescription(String title, String type) {
        return callApi(buildDescriptionPrompt(title, type), 300);
    }

    /**
     * Generates full in-depth content — like a proper ChatGPT article.
     * Token limit raised to 4096 to allow complete, untruncated output.
     */
    public static String generateContent(String title, String type) {
        return callApi(buildContentPrompt(title, type), 4096);
    }

    // ════════════════════════════════════════════════════════════════════
    // PROMPTS
    // ════════════════════════════════════════════════════════════════════

    private static String buildTitlePrompt(String topic, String type) {
        switch (type.toLowerCase()) {
            case "resource":
                return "Generate ONE catchy, professional title for a downloadable resource (PDF/ebook/guide) about: \""
                        + topic + "\". "
                        + "Reply with ONLY the title — no quotes, no explanation, no extra text. Max 10 words.";
            case "podcast":
                return "Generate ONE engaging podcast episode title about: \""
                        + topic + "\". "
                        + "Reply with ONLY the title — no quotes, no explanation, no extra text. Max 10 words.";
            default: // blog
                return "Generate ONE compelling blog post title about: \""
                        + topic + "\". "
                        + "Reply with ONLY the title — no quotes, no explanation, no extra text. Max 12 words.";
        }
    }

    private static String buildDescriptionPrompt(String title, String type) {
        switch (type.toLowerCase()) {
            case "resource":
                return "Write a 2-3 sentence description for a downloadable resource titled: \""
                        + title + "\". "
                        + "Mention what the reader will learn or gain. Professional tone. "
                        + "Plain text only — no markdown, no bullet points, no headings.";
            case "podcast":
                return "Write a 2-3 sentence description for a podcast episode titled: \""
                        + title + "\". "
                        + "Engaging friendly tone. Mention key topics covered. "
                        + "Plain text only — no markdown, no bullet points, no headings.";
            default: // blog
                return "Generate an SEO-friendly blog description in 150 characters for a blog post titled: \""
                        + title + "\". "
                        + "Make it engaging and keyword-rich. "
                        + "Plain text only — no markdown, no bullet points, no headings.";
        }
    }

    private static String buildContentPrompt(String title, String type) {
        switch (type.toLowerCase()) {

            case "resource":
                return "Write a thorough, detailed resource guide for: \""
                        + title + "\". "
                        + "Structure it with these clearly labeled sections using ### for headings:\n\n"
                        + "### Overview\n"
                        + "Write 2-3 paragraphs explaining the topic in depth — what it is, why it matters, and what problem it solves.\n\n"
                        + "### Who This Is For\n"
                        + "Write 1-2 paragraphs describing exactly who will benefit most from this resource.\n\n"
                        + "### What You Will Learn\n"
                        + "List 5-7 learning outcomes. For each one, write 2-3 sentences explaining what the reader will gain.\n\n"
                        + "### Key Topics Covered\n"
                        + "Cover 5-6 major topics. For each topic write a full paragraph (3-4 sentences) explaining it clearly.\n\n"
                        + "### Practical Application\n"
                        + "Write 2-3 paragraphs explaining how to apply this knowledge in real-world scenarios with examples.\n\n"
                        + "### Conclusion\n"
                        + "Write 1-2 paragraphs wrapping up and encouraging the reader to use the resource.\n\n"
                        + "Requirements: minimum 700-900 words total. Be thorough, educational, and professional. "
                        + "Do NOT truncate — write the complete guide.";

            case "podcast":
                return "Write comprehensive podcast show notes for an episode titled: \""
                        + title + "\". "
                        + "Structure it with these sections using ### for headings:\n\n"
                        + "### Episode Overview\n"
                        + "Write 2-3 paragraphs giving a full summary of what this episode covers and why it's worth listening to.\n\n"
                        + "### What We Discuss\n"
                        + "Cover 5-6 key topics discussed in the episode. For each topic write 2-3 sentences explaining what was covered.\n\n"
                        + "### Key Insights & Takeaways\n"
                        + "Write 4-5 major insights from the episode. Each insight should be a short paragraph (2-3 sentences).\n\n"
                        + "### Who Should Listen\n"
                        + "Write 1-2 paragraphs describing who will get the most value from this episode.\n\n"
                        + "### Episode Highlights\n"
                        + "Write 3-4 highlight moments or key quotes from the episode described in 2-3 sentences each.\n\n"
                        + "Requirements: minimum 500-700 words. Engaging, conversational, informative tone. "
                        + "Do NOT truncate — write the complete show notes.";

            default: // blog
                return "Write a comprehensive, in-depth blog post titled: \""
                        + title + "\". "
                        + "This must be a full professional article — detailed, thorough, and educational. "
                        + "Do NOT write a short summary. Write like a knowledgeable expert explaining the topic fully.\n\n"
                        + "Use the following structure with ### for all section headings:\n\n"
                        + "### Introduction\n"
                        + "Write 3 paragraphs: (1) Hook the reader with why this topic matters today. "
                        + "(2) Explain the core problem or opportunity this topic addresses. "
                        + "(3) Tell the reader exactly what they will learn in this article.\n\n"
                        + "### [Choose a relevant heading for the first major concept]\n"
                        + "Write 3-4 paragraphs explaining the foundational concepts in depth. "
                        + "Define key terms, explain how things work, and give context.\n\n"
                        + "### [Choose a relevant heading for the second major concept]\n"
                        + "Write 3-4 paragraphs going deeper — cover the next important aspect with real examples.\n\n"
                        + "### [Choose a relevant heading for the third major concept]\n"
                        + "Write 3-4 paragraphs on a third important aspect. Include practical details and use cases.\n\n"
                        + "### [Choose a relevant heading for the fourth major concept]\n"
                        + "Write 3-4 paragraphs covering advanced concepts, features, or real-world applications.\n\n"
                        + "### Best Practices and Common Mistakes\n"
                        + "Write 3-4 paragraphs covering what experts recommend and what beginners commonly get wrong. "
                        + "Be specific with actionable advice.\n\n"
                        + "### Conclusion\n"
                        + "Write 2-3 paragraphs: (1) Summarize the key points covered. "
                        + "(2) Explain the bigger picture and why mastering this topic matters. "
                        + "(3) Encourage the reader with next steps.\n\n"
                        + "IMPORTANT REQUIREMENTS:\n"
                        + "- Minimum 1000-1300 words\n"
                        + "- Every section must be fully written — no placeholders\n"
                        + "- Include real-world examples in each section\n"
                        + "- Write clearly so both beginners and intermediate readers learn something\n"
                        + "- Do NOT truncate the article — write it completely from Introduction to Conclusion";
        }
    }

    // ════════════════════════════════════════════════════════════════════
    // HTTP CALL TO GROQ API (OpenAI-compatible format)
    // ════════════════════════════════════════════════════════════════════

    private static String callApi(String prompt, int maxTokens) {
        try {
            URL url = new URL(API_URL);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setRequestProperty("Authorization", "Bearer " + API_KEY);
            conn.setDoOutput(true);
            conn.setConnectTimeout(15000);
            conn.setReadTimeout(60000); // 60s — longer content needs more time

            String jsonBody = "{"
                    + "\"model\": \"" + MODEL + "\","
                    + "\"max_tokens\": " + maxTokens + ","
                    + "\"temperature\": 0.7,"
                    + "\"messages\": ["
                    + "  {"
                    + "    \"role\": \"system\","
                    + "    \"content\": \"You are an expert content writer and educator. "
                    + "You write comprehensive, detailed, well-structured articles "
                    + "that fully explain topics in depth — similar to a high-quality "
                    + "Medium or HubSpot blog post. Never truncate your response. "
                    + "Always complete the full article as instructed.\""
                    + "  },"
                    + "  {"
                    + "    \"role\": \"user\","
                    + "    \"content\": \"" + escapeJson(prompt) + "\""
                    + "  }"
                    + "]"
                    + "}";

            try (OutputStream os = conn.getOutputStream()) {
                os.write(jsonBody.getBytes(StandardCharsets.UTF_8));
            }

            int status = conn.getResponseCode();
            InputStream is = (status >= 200 && status < 300)
                    ? conn.getInputStream()
                    : conn.getErrorStream();

            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(is, StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null)
                    sb.append(line);
            }

            if (status != 200) {
                System.err.println("Groq API error " + status + ": " + sb);
                return null;
            }

            return extractText(sb.toString());

        } catch (Exception e) {
            System.err.println("AIGeneratorUtil error: " + e.getMessage());
            return null;
        }
    }

    // ════════════════════════════════════════════════════════════════════
    // RESPONSE PARSER
    // ════════════════════════════════════════════════════════════════════

    private static String extractText(String json) {
        try {
            int choicesIdx = json.indexOf("\"choices\"");
            if (choicesIdx == -1) {
                System.err.println("AIGeneratorUtil: no 'choices' in response: " + json);
                return null;
            }

            int contentIdx = json.indexOf("\"content\":", choicesIdx);
            if (contentIdx == -1) {
                System.err.println("AIGeneratorUtil: no 'content' in choices: " + json);
                return null;
            }

            int start = contentIdx + 10;
            while (start < json.length() && json.charAt(start) != '"')
                start++;
            start++;

            StringBuilder result = new StringBuilder();
            int i = start;
            while (i < json.length()) {
                char c = json.charAt(i);
                if (c == '"' && json.charAt(i - 1) != '\\')
                    break;
                if (c == '\\' && i + 1 < json.length()) {
                    char next = json.charAt(i + 1);
                    switch (next) {
                        case 'n':
                            result.append('\n');
                            i += 2;
                            continue;
                        case 't':
                            result.append('\t');
                            i += 2;
                            continue;
                        case '"':
                            result.append('"');
                            i += 2;
                            continue;
                        case '\\':
                            result.append('\\');
                            i += 2;
                            continue;
                        case 'r':
                            result.append('\r');
                            i += 2;
                            continue;
                    }
                }
                result.append(c);
                i++;
            }

            String text = result.toString().trim();
            return text.isEmpty() ? null : text;

        } catch (Exception e) {
            System.err.println("AIGeneratorUtil parse error: " + e.getMessage());
            return null;
        }
    }

    // ════════════════════════════════════════════════════════════════════
    // JSON ESCAPE HELPER
    // ════════════════════════════════════════════════════════════════════

    private static String escapeJson(String s) {
        if (s == null)
            return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}