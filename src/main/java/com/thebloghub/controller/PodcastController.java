package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;
import com.thebloghub.dao.PodcastDAO;
import com.thebloghub.model.Podcast;
import java.util.List;

@Controller
@RequestMapping("/podcasts")
public class PodcastController {

    // 1. Public View (For Readers)
    @GetMapping("/explore")
    public String explorePodcasts(Model model) {
        PodcastDAO dao = new PodcastDAO();
        // Database se saare podcasts mangwayein (All Authors)
        // model.addAttribute("allPodcasts", dao.getAllPodcasts());
        return "visitor/podcasts"; 
    }

    // 2. Download Resource (Reader Permission)
    @GetMapping("/download/{id}")
    @ResponseBody
    public String downloadResource(@PathVariable int id, HttpSession session) {
        if (session.getAttribute("userEmail") == null) {
            return "Please login to download!";
        }
        // Logic to serve file download
        return "Downloading...";
    }
}