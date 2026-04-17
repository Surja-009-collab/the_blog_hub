package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import jakarta.servlet.http.HttpSession;

/**
 * BlogController handles the public viewing of blog posts, 
 * category filtering, and individual blog details.
 */
@Controller
public class BlogController {

    /**
     * Display all blogs on the main explore page.
     * Maps to /visitor/blogs.jsp.
     */
	/*
	 * @GetMapping("/blogs") // Ye primary rahega public String showAllBlogs(Model
	 * model) { return "visitor/blogs"; }
	 */

    /**
     * Display blogs based on a specific category.
     * Maps to /visitor/categories.jsp.
     */
    @GetMapping("/blogs/category")
    public String blogsByCategory(@RequestParam("type") String category, Model model) {
        System.out.println("Filtering blogs by category: " + category);
        
        model.addAttribute("selectedCategory", category);
        return "visitor/categories";
    }

    /**
     * FIXED: Display the full content of a single blog post.
     * Handles the 404 path found in image_7464db.png.
     */
    @GetMapping("/blog/view/{id}")
    public String viewBlogDetails(@PathVariable("id") int blogId, Model model, HttpSession session) {
        System.out.println("Fetching details for Blog ID: " + blogId);
        
        // Logic: Get blog content by ID from Database
        model.addAttribute("blogId", blogId);
        
        // Checking session to decide which layout to show
        if (session.getAttribute("userRole") != null && session.getAttribute("userRole").equals("author")) {
            return "author/blog_details"; // From author folder
        }
        
        // Returning to visitor folder to fix the 404 error
        return "visitor/blog_details"; 
    }

    /**
     * Search functionality for blogs.
     */
    @GetMapping("/blogs/search")
    public String searchBlogs(@RequestParam("query") String query, Model model) {
        System.out.println("Searching blogs for: " + query);
        
        model.addAttribute("searchQuery", query);
        return "visitor/blogs";
    }
}