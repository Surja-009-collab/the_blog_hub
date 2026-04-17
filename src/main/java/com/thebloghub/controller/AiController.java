package com.thebloghub.controller;

import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;
import com.thebloghub.util.AIGeneratorUtil;

/**
 * REST controller for AI-powered content generation.
 * All endpoints require login. Returns plain text (not JSON).
 *
 * Endpoints:
 *   POST /ai/generate-title        — generate a title from a topic keyword
 *   POST /ai/generate-description  — generate a description from a title
 *   POST /ai/generate-content      — generate full content from a title
 */
@RestController
@RequestMapping("/ai")
public class AiController {

    // ── Auth guard ────────────────────────────────────────────────────
    private boolean isLoggedIn(HttpSession session) {
        return session.getAttribute("userEmail") != null;
    }

    // ── Generate Title ────────────────────────────────────────────────
    /**
     * POST /ai/generate-title
     * Params: topic (string), type (blog|resource|podcast)
     * Returns: plain text title
     */
    @PostMapping("/generate-title")
    public String generateTitle(
            @RequestParam("topic") String topic,
            @RequestParam(value = "type", defaultValue = "blog") String type,
            HttpSession session) {

        if (!isLoggedIn(session)) return "error:unauthorized";
        if (topic == null || topic.trim().isEmpty()) return "error:empty_topic";

        String result = AIGeneratorUtil.generateTitle(topic.trim(), type);
        return (result != null && !result.isEmpty()) ? result : "error:generation_failed";
    }

    // ── Generate Description ──────────────────────────────────────────
    /**
     * POST /ai/generate-description
     * Params: title (string), type (blog|resource|podcast)
     * Returns: plain text description (2-3 sentences)
     */
    @PostMapping("/generate-description")
    public String generateDescription(
            @RequestParam("title") String title,
            @RequestParam(value = "type", defaultValue = "blog") String type,
            HttpSession session) {

        if (!isLoggedIn(session)) return "error:unauthorized";
        if (title == null || title.trim().isEmpty()) return "error:empty_title";

        String result = AIGeneratorUtil.generateDescription(title.trim(), type);
        return (result != null && !result.isEmpty()) ? result : "error:generation_failed";
    }

    // ── Generate Full Content ─────────────────────────────────────────
    /**
     * POST /ai/generate-content
     * Params: title (string), type (blog|resource|podcast)
     * Returns: plain text content (multi-paragraph)
     */
    @PostMapping("/generate-content")
    public String generateContent(
            @RequestParam("title") String title,
            @RequestParam(value = "type", defaultValue = "blog") String type,
            HttpSession session) {

        if (!isLoggedIn(session)) return "error:unauthorized";
        if (title == null || title.trim().isEmpty()) return "error:empty_title";

        String result = AIGeneratorUtil.generateContent(title.trim(), type);
        return (result != null && !result.isEmpty()) ? result : "error:generation_failed";
    }
}