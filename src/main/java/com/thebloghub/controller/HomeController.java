package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * HomeController
 * ──────────────
 * Handles the root URL so typing http://localhost:8084/the_bloghub/
 * redirects to the landing page instead of showing a 404.
 *
 * PLACE THIS FILE IN: com/thebloghub/controller/HomeController.java
 */
@Controller
public class HomeController {

    /**
     * Root URL handler:
     * http://localhost:8084/the_bloghub/  →  auth/landing
     *
     * This is what index.jsp should do too — but Spring MVC
     * intercepts requests before index.jsp runs, so we need this.
     */
    @GetMapping("/landing")
    public String landing() {
        return "auth/landing";   // /WEB-INF/views/auth/landing.jsp
    }
}