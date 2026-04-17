package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.thebloghub.dao.*;
import com.thebloghub.model.*;
import java.util.List;
import com.thebloghub.dao.AboutDAO;
import com.thebloghub.dao.InquiryDAO;
import com.thebloghub.model.About;
import com.thebloghub.model.Inquiry;
import org.springframework.web.multipart.MultipartFile;
import java.io.File;
//Add import at top:
import com.thebloghub.dao.ContactInfoDAO;
import com.thebloghub.model.ContactInfo;



@Controller
@RequestMapping("/viewer")
public class ViewerController {

    // ── Session guard helper ──────────────────────────────
    private boolean isViewer(HttpSession session) {
        String role = (String) session.getAttribute("userRole");
        return "viewer".equalsIgnoreCase(role);
    }

    private Integer getUserId(HttpSession session) {
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) {
            User user = (User) session.getAttribute("user");
            if (user != null) userId = user.getId();
        }
        return userId;
    }

    // ── HOME ─────────────────────────────────────────────
    @GetMapping({"/home", "/", ""})
    public String home(HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
     
        java.util.List<com.thebloghub.model.Blog> latest =
            new com.thebloghub.dao.BlogDAO().getPublishedBlogs();
        if (latest.size() > 6) latest = latest.subList(0, 6);
     
        com.thebloghub.dao.InteractionDAO iDao = new com.thebloghub.dao.InteractionDAO();
        Integer userId = getUserId(session);
     
        for (com.thebloghub.model.Blog b : latest) {
            // Real like count from likes table
            b.setLikes(iDao.getLikeCount(b.getId(), "blog"));
            // Whether THIS viewer already liked this blog
            if (userId != null) {
                b.setLikedByCurrentUser(iDao.isLikedByUser(userId, b.getId(), "blog"));
            }
        }
     
        model.addAttribute("blogs", latest);
        return "viewer/home";
    }
     
    @GetMapping("/blogs")
    public String blogs(
            @RequestParam(value="category", required=false) String category,
            HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
     
        com.thebloghub.dao.BlogDAO dao = new com.thebloghub.dao.BlogDAO();
        java.util.List<com.thebloghub.model.Blog> blogs =
            (category != null && !category.isEmpty() && !category.equals("All"))
            ? dao.getPublishedBlogsByCategory(category)
            : dao.getPublishedBlogs();
     
        com.thebloghub.dao.InteractionDAO iDao = new com.thebloghub.dao.InteractionDAO();
        Integer userId = getUserId(session);
     
        for (com.thebloghub.model.Blog b : blogs) {
            b.setLikes(iDao.getLikeCount(b.getId(), "blog"));
            if (userId != null) {
                b.setLikedByCurrentUser(iDao.isLikedByUser(userId, b.getId(), "blog"));
            }
        }
     
        model.addAttribute("blogs", blogs);
        model.addAttribute("selectedCategory", category != null ? category : "All");
        return "viewer/blogs";
    }

    // ── BLOG DETAIL ──────────────────────────────────────
    @GetMapping("/blog/{id}")
    public String blogDetails(@PathVariable int id, HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
     
        BlogDAO blogDao     = new BlogDAO();
        InteractionDAO iDao = new InteractionDAO();
     
        Blog blog = blogDao.getPublishedBlogById(id);
        if (blog == null) return "redirect:/viewer/blogs";
     
        // View count — once per session per blog
        String sessionKey = "viewedBlogs";
        java.util.Set<Integer> viewed =
            (java.util.Set<Integer>) session.getAttribute(sessionKey);
        if (viewed == null) {
            viewed = new java.util.HashSet<>();
            session.setAttribute(sessionKey, viewed);
        }
        if (!viewed.contains(id)) {
            blogDao.incrementView(id);
            viewed.add(id);
            blog = blogDao.getPublishedBlogById(id);
        }
     
        Integer userId = getUserId(session);
        int uid = userId != null ? userId : 0;
     
        int likeCount   = iDao.getLikeCount(id, "blog");
        boolean isLiked = uid > 0 && iDao.isLikedByUser(uid, id, "blog");
     
        // ── FIX: pass userId so likedByCurrentUser is set on each comment ──
        java.util.List<com.thebloghub.model.Comment> comments =
            iDao.getComments(id, "blog", uid);
     
        java.util.List<com.thebloghub.model.Blog> related =
            blogDao.getRelatedBlogs(id, blog.getCategory());
     
        // Count top-level comments + all nested replies
        int totalCommentCount = 0;
        for (com.thebloghub.model.Comment c : comments) {
            totalCommentCount++;                     // the comment itself
            totalCommentCount += c.getReplies().size(); // its replies
        }

        model.addAttribute("blog",         blog);
        model.addAttribute("likeCount",    likeCount);
        model.addAttribute("isLiked",      isLiked);
        model.addAttribute("comments",     comments);
        model.addAttribute("commentCount", totalCommentCount);
        model.addAttribute("related",      related);
        return "viewer/blog_details";
    }

    // ── PODCASTS ─────────────────────────────────────────
    @GetMapping("/podcasts")
    public String podcasts(HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
     
        com.thebloghub.dao.PodcastDAO podDao = new com.thebloghub.dao.PodcastDAO();
        com.thebloghub.dao.InteractionDAO iDao = new com.thebloghub.dao.InteractionDAO();
        Integer userId = getUserId(session);
     
        java.util.List<com.thebloghub.model.Podcast> podcasts = podDao.getApprovedPodcasts();
     
        for (com.thebloghub.model.Podcast p : podcasts) {
            // real like count from interactions table
            p.setLikes(iDao.getLikeCount(p.getId(), "podcast"));
            // whether this viewer already liked this podcast
            if (userId != null) {
                p.setLikedByCurrentUser(iDao.isLikedByUser(userId, p.getId(), "podcast"));
            }
        }
     
        model.addAttribute("podcasts", podcasts);
        return "viewer/podcasts";
    }

    // ── RESOURCES ────────────────────────────────────────
    @GetMapping("/resources")
    public String resources(HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
     
        ResourceDAO resDao = new ResourceDAO();
        InteractionDAO iDao = new InteractionDAO();
        Integer userId = getUserId(session);
     
        List<Resource> resources = resDao.getPublicApprovedResources();
        for (Resource r : resources) {
            r.setLikes(iDao.getLikeCount(r.getId(), "resource"));
            if (userId != null) {
                r.setLikedByCurrentUser(iDao.isLikedByUser(userId, r.getId(), "resource"));
            }
        }
        model.addAttribute("resources", resources);
        return "viewer/resources";
    }

    // ── RESOURCE DETAIL ──────────────────────────────────
    @GetMapping("/resource/{id}")
    public String resourceDetail(@PathVariable int id, HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
        ResourceDAO resDao = new ResourceDAO();
        InteractionDAO iDao = new InteractionDAO();
        Resource res = resDao.getResourceById(id);
        if (res == null) return "redirect:/viewer/resources";
        Integer userId = getUserId(session);
        int likeCount = iDao.getLikeCount(id, "resource");
        boolean isLiked = userId != null && iDao.isLikedByUser(userId, id, "resource");
        List<Comment> comments = iDao.getComments(id, "resource");
        model.addAttribute("resource", res);
        model.addAttribute("likeCount", likeCount);
        model.addAttribute("isLiked", isLiked);
        model.addAttribute("comments", comments);
        model.addAttribute("commentCount", comments.size());
        model.addAttribute("related", resDao.getRelatedResources(id, res.getType()));
        return "viewer/resource_detail";
    }

    // ── DOWNLOAD ─────────────────────────────────────────
    @GetMapping("/resource/download/{id}")
    public void download(@PathVariable int id,
                         HttpSession session,
                         HttpServletRequest request,
                         HttpServletResponse response) throws Exception {
        if (!isViewer(session)) {
            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        ResourceDAO dao = new ResourceDAO();
        Resource res = dao.getResourceById(id);
        if (res == null) {
            response.sendRedirect(request.getContextPath() + "/viewer/resources");
            return;
        }

        dao.incrementDownloads(id);

        String filePath = res.getFilePath();

        if (filePath != null && !filePath.isEmpty()) {
            String realPath = session.getServletContext().getRealPath("/") + filePath;
            java.io.File file = new java.io.File(realPath);

            if (file.exists()) {
                String fileName = file.getName();
                String mimeType = session.getServletContext().getMimeType(realPath);
                if (mimeType == null) mimeType = "application/octet-stream";

                response.setContentType(mimeType);
                response.setHeader("Content-Disposition",
                    "attachment; filename=\"" + fileName + "\"");
                response.setContentLengthLong(file.length());

                try (java.io.FileInputStream fis = new java.io.FileInputStream(file);
                     java.io.OutputStream os = response.getOutputStream()) {
                    byte[] buffer = new byte[8192];
                    int bytesRead;
                    while ((bytesRead = fis.read(buffer)) != -1) {
                        os.write(buffer, 0, bytesRead);
                    }
                    os.flush();
                }
                return;
            }
        }

        // Fallback for external URLs (Link / Course type)
        if (res.getExternalUrl() != null && !res.getExternalUrl().isEmpty()) {
            response.sendRedirect(res.getExternalUrl());
        } else {
            response.sendRedirect(request.getContextPath() + "/viewer/resources");
        }
    }

 // ── REPLACE your existing /viewer/profile GET mapping with this ────────
    @GetMapping("/profile")
    public String showProfile(HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
        // Always reload user from DB so profile photo is fresh
        String email = (String) session.getAttribute("userEmail");
        User user = new UserDAO().getUserByEmail(email);
        session.setAttribute("user", user);
        model.addAttribute("user", user);
        return "viewer/profile";
    }
     
    // ── REPLACE your existing /viewer/update-profile POST mapping with this ─
    @PostMapping("/update-profile")
    @ResponseBody
    public String updateProfile(
            @RequestParam(value = "fullName",     required = false) String        fullName,
            @RequestParam(value = "bio",          required = false) String        bio,
            @RequestParam(value = "instagram",    required = false) String        instagram,
            @RequestParam(value = "website",      required = false) String        website,
            @RequestParam(value = "profilePhoto", required = false) MultipartFile photo,
            HttpSession session) {
     
        if (!isViewer(session)) return "error";
     
        User current = (User) session.getAttribute("user");
        if (current == null) return "error";
     
        User updated = new User();
        updated.setId(current.getId());
        updated.setFullName(fullName   != null ? fullName   : current.getFullName());
        updated.setBio(bio             != null ? bio        : current.getBio());
        updated.setInstagram(instagram != null ? instagram  : current.getInstagram());
        updated.setWebsite(website     != null ? website    : current.getWebsite());
     
        // Handle photo upload — exact same logic as AuthorController
        if (photo != null && !photo.isEmpty()) {
            try {
                String fn = "profile_" + current.getId() + "_" + System.currentTimeMillis() + ".png";
                photo.transferTo(new File(getUploadDir(session, "profiles") + fn));
                updated.setProfilePhoto("assets/profiles/" + fn);
            } catch (Exception e) {
                e.printStackTrace();
                updated.setProfilePhoto(current.getProfilePhoto()); // keep old photo on error
            }
        } else {
            updated.setProfilePhoto(current.getProfilePhoto()); // no new photo = keep existing
        }
     
        if (new UserDAO().updateProfile(updated)) {
            session.setAttribute("user", updated); // update session so navbar photo refreshes
            return "success";
        }
        return "fail";
    }
     
    // ── REPLACE your existing /viewer/change-password POST mapping with this ─
    @PostMapping("/change-password")
    @ResponseBody
    public String changePassword(
            @RequestParam("oldPassword") String oldPass,
            @RequestParam("newPassword") String newPass,
            HttpSession session) {
     
        if (!isViewer(session)) return "error";
        User user = (User) session.getAttribute("user");
        if (user == null) return "error";
        return new UserDAO().verifyAndChangePassword(user.getId(), oldPass, newPass)
               ? "success" : "fail";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        if (session != null) session.invalidate();
        return "redirect:/auth/login?status=logged_out";
    }
    
 // Replace your about() method with this:
    @GetMapping("/about")
    public String about(HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
        model.addAttribute("about", new AboutDAO().getAboutData());
        return "viewer/about";
    }

 // Add this new POST mapping for contact form:
    
    @GetMapping("/contact")
    public String contact(HttpSession session, Model model) {
        if (!isViewer(session)) return "redirect:/auth/login";
        model.addAttribute("contact", new ContactInfoDAO().getContactInfo());
        model.addAttribute("user", session.getAttribute("user"));
        return "viewer/contact";
    }
    
    @PostMapping("/contact")
    public String handleContact(HttpServletRequest request, HttpSession session) {
        String name    = request.getParameter("name");
        String subject = request.getParameter("subject");
        String message = request.getParameter("message");
        String email   = (String) session.getAttribute("userEmail");

        Inquiry inquiry = new Inquiry();
        inquiry.setName(name);
        inquiry.setEmail(email);
        inquiry.setSubject(subject);
        inquiry.setMessage(message);

        new InquiryDAO().saveInquiry(inquiry);
        return "redirect:/viewer/contact?success=true";
    }
    
 // ── Add this helper method inside ViewerController class ───────────────
    private String getUploadDir(HttpSession session, String subFolder) {
        String path = session.getServletContext().getRealPath("/") + "assets/" + subFolder + "/";
        new File(path).mkdirs();
        return path;
    }
    

    
    @GetMapping("/news")     public String news(HttpSession s)       { if(!isViewer(s)) return "redirect:/auth/login"; return "viewer/news"; }
    @GetMapping("/categories") public String categories(HttpSession s) { if(!isViewer(s)) return "redirect:/auth/login"; return "viewer/categories"; }
}