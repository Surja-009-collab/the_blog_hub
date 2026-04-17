package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.thebloghub.dao.UserDAO;

@Controller
public class VerifyController {

    @GetMapping("/verify")
    public String verifyUser(@RequestParam("token") String token, Model model) {

        UserDAO dao = new UserDAO();
        boolean status = dao.verifyUser(token);

        if (status) {
            model.addAttribute("message", "Your email has been verified successfully!");
        } else {
            model.addAttribute("message", "Invalid or expired verification link!");
        }

        return "auth/verify-result";
    }
}