package com.thebloghub.controller;

import java.io.File;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import com.thebloghub.dao.AboutDAO;
import com.thebloghub.dao.BlogDAO;
import com.thebloghub.dao.InquiryDAO;
import com.thebloghub.dao.PodcastDAO;
import com.thebloghub.dao.UserDAO;
import com.thebloghub.model.User;
import com.thebloghub.util.DBConnection;
import com.thebloghub.util.EmailUtil;
import com.thebloghub.model.About;
import com.thebloghub.model.Blog;
import com.thebloghub.model.Podcast;
import com.thebloghub.model.Resource;
import com.thebloghub.dao.ResourceDAO;
//Add import at top:
import com.thebloghub.dao.ContactInfoDAO;
import com.thebloghub.model.ContactInfo;
import com.thebloghub.model.Inquiry;



@Controller
@RequestMapping("/admin")
public class AdminController {

    // ── Security Check ─────────────────────────────────────────────────
    private boolean isNotAdmin(HttpSession session) {
        String role = (String) session.getAttribute("userRole");
        return session.getAttribute("userEmail") == null || !"admin".equalsIgnoreCase(role);
    }

    // ── DASHBOARD ─────────────────────────────────────────────────────
    @GetMapping("/dashboard")
    public String adminDashboard(HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login?error=please_login";

        UserDAO     userDAO = new UserDAO();
        BlogDAO     blogDAO = new BlogDAO();
        PodcastDAO  podDAO  = new PodcastDAO();
        ResourceDAO resDAO  = new ResourceDAO();

        List<User>     allUsers = userDAO.getAllUsers();
        List<Blog>     allBlogs = blogDAO.getAllBlogs();
        List<Podcast>  allPods  = podDAO.getAllPodcasts();
        List<Resource> allRes   = resDAO.getAllResources();

        model.addAttribute("totalUsers",     allUsers.size());
        model.addAttribute("totalBlogs",     allBlogs.size());
        model.addAttribute("totalPods",      allPods.size());
        model.addAttribute("totalResources", allRes.size());

        model.addAttribute("pendingBlogs",     blogDAO.countByStatus("pending"));
        model.addAttribute("pendingResources", resDAO.countByStatus("pending"));

        long totalViews = allBlogs.stream().mapToLong(Blog::getViews).sum();
        model.addAttribute("totalViews", totalViews);

        model.addAttribute("newInquiries", new InquiryDAO().countNewInquiries());

        List<Blog> recentBlogs = allBlogs.size() > 5 ? allBlogs.subList(0, 5) : allBlogs;
        model.addAttribute("recentBlogs", recentBlogs);

        List<User> recentUsers = allUsers.size() > 5 ? allUsers.subList(0, 5) : allUsers;
        model.addAttribute("recentUsers", recentUsers);

        return "admin/dashboard";
    }

    // ── MANAGE USERS — list ────────────────────────────────────────────
    @GetMapping("/manage-users")
    public String manageUsers(HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        model.addAttribute("userList", new UserDAO().getAllUsersWithContentCount());
        return "admin/manage_users";
    }

    // ── ADD USER ──────────────────────────────────────────────────────
    @PostMapping("/add-user")
    @ResponseBody
    public String addUser(
            @RequestParam("fullName")  String fullName,
            @RequestParam("email")     String email,
            @RequestParam("password")  String password,
            @RequestParam("role")      String role,
            HttpSession session) {

        if (isNotAdmin(session)) return "error:unauthorized";
        if (!role.equals("author") && !role.equals("viewer")) role = "viewer";

        UserDAO dao = new UserDAO();
        if (dao.getUserByEmail(email) != null) return "duplicate";

        User u = new User();
        u.setFullName(fullName.trim());
        u.setEmail(email.trim().toLowerCase());
        u.setPassword(password);
        u.setRole(role);
        return dao.addUser(u) ? "success" : "fail";
    }

    // ── EDIT USER ─────────────────────────────────────────────────────
    @PostMapping("/edit-user")
    @ResponseBody
    public String editUser(
            @RequestParam("id")       int    id,
            @RequestParam("fullName") String fullName,
            @RequestParam("email")    String email,
            @RequestParam(value = "password", required = false) String password,
            @RequestParam("role")     String role,
            HttpSession session) {

        if (isNotAdmin(session)) return "error:unauthorized";
        if (!role.equals("author") && !role.equals("viewer")) role = "viewer";

        UserDAO dao = new UserDAO();
        User existing = dao.getUserByEmail(email.trim().toLowerCase());
        if (existing != null && existing.getId() != id) return "duplicate";

        User u = new User();
        u.setId(id);
        u.setFullName(fullName.trim());
        u.setEmail(email.trim().toLowerCase());
        u.setRole(role);

        boolean result;
        if (password != null && !password.trim().isEmpty()) {
            u.setPassword(password);
            result = dao.adminUpdateUserWithPassword(u);
        } else {
            result = dao.adminUpdateUser(u);
        }
        return result ? "success" : "fail";
    }

    // ── DELETE USER ───────────────────────────────────────────────────
    @PostMapping("/delete-user")
    @ResponseBody
    public String deleteUser(@RequestParam("id") int id, HttpSession session) {
        if (isNotAdmin(session)) return "error:unauthorized";
        return new UserDAO().deleteUser(id) ? "success" : "fail";
    }

    // ── TOGGLE USER STATUS ────────────────────────────────────────────
    @PostMapping("/toggle-user-status")
    @ResponseBody
    public String toggleUserStatus(
            @RequestParam("id")       int id,
            @RequestParam("isActive") int isActive,
            HttpSession session) {
        if (isNotAdmin(session)) return "error:unauthorized";
        return new UserDAO().setUserActiveStatus(id, isActive) ? "success" : "fail";
    }

    // ── MANAGE BLOGS ──────────────────────────────────────────────────
    @GetMapping("/manage-blogs")
    public String manageBlogs(HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        model.addAttribute("blogList", new BlogDAO().getAllBlogs());
        return "admin/manage_blogs";
    }

    // ── PROFILE (GET) ─────────────────────────────────────────────────
    @GetMapping("/profile")
    public String profile(HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        String email = (String) session.getAttribute("userEmail");
        User user = new UserDAO().getUserByEmail(email);
        session.setAttribute("user", user);   // keep session in sync
        model.addAttribute("user", user);
        return "admin/profile";
    }

    // ── PROFILE (POST) — FIX: use @RequestParam instead of @ModelAttribute
    //    so MultipartFile profilePhoto doesn't try to bind to User.profilePhoto (String)
    @PostMapping("/update-profile")
    @ResponseBody
    public String updateAdminProfile(
            @RequestParam(value = "fullName",     required = false) String fullName,
            @RequestParam(value = "bio",          required = false) String bio,
            @RequestParam(value = "website",      required = false) String website,
            @RequestParam(value = "instagram",    required = false) String instagram,
            @RequestParam(value = "profilePhoto", required = false) MultipartFile photo,
            HttpSession session) {

        if (isNotAdmin(session)) return "error:unauthorized";

        String email = (String) session.getAttribute("userEmail");
        UserDAO dao  = new UserDAO();
        User current = dao.getUserByEmail(email);
        if (current == null) return "error:no_user";

        User updated = new User();
        updated.setId(current.getId());
        updated.setEmail(email);
        updated.setFullName(fullName  != null && !fullName.trim().isEmpty()  ? fullName.trim()  : current.getFullName());
        updated.setBio(bio            != null ? bio.trim()       : current.getBio());
        updated.setWebsite(website    != null ? website.trim()   : current.getWebsite());
        updated.setInstagram(instagram!= null ? instagram.trim() : current.getInstagram());

        // Handle photo upload
        if (photo != null && !photo.isEmpty()) {
            try {
                String ext = photo.getOriginalFilename();
                if (ext == null) { updated.setProfilePhoto(current.getProfilePhoto()); }
                else {
                    String uploadDir = session.getServletContext().getRealPath("/") + "assets/profiles/";
                    new File(uploadDir).mkdirs();
                    String fileName = "profile_" + current.getId() + "_" + System.currentTimeMillis() + ".png";
                    photo.transferTo(new File(uploadDir + fileName));
                    updated.setProfilePhoto("assets/profiles/" + fileName);
                }
            } catch (Exception e) {
                e.printStackTrace();
                updated.setProfilePhoto(current.getProfilePhoto());
            }
        } else {
            updated.setProfilePhoto(current.getProfilePhoto());
        }

        boolean ok = dao.updateProfile(updated);
        if (ok) {
            session.setAttribute("user", updated); // keep session fresh
        }
        return ok ? "success" : "fail";
    }

    // ── LOGOUT ────────────────────────────────────────────────────────
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        if (session != null) session.invalidate();
        return "redirect:/visitor/home";
    }

    // ── INQUIRIES ─────────────────────────────────────────────────────
    @GetMapping("/inquiries")
    public String showInquiries(HttpSession session, HttpServletRequest request) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        request.setAttribute("inquiries", new InquiryDAO().getAllInquiries());
        return "admin/manage_inquiries";
    }

    @PostMapping("/reply-inquiry")
    @ResponseBody
    public String replyInquiry(@RequestParam("id") int id, @RequestParam("reply") String reply) {
        InquiryDAO dao = new InquiryDAO();
        boolean saved = dao.saveReply(id, reply);
        if (saved) {
            // Send reply email
            try {
                Inquiry inq = dao.getInquiryById(id);
                if (inq != null && inq.getEmail() != null) {
                    EmailUtil.sendReplyEmail(inq.getEmail(), inq.getName(), 
                                             inq.getSubject(), reply);
                }
            } catch (Exception e) { e.printStackTrace(); }
        }
        return saved ? "success" : "fail";
    }

    @PostMapping("/delete-inquiry")
    @ResponseBody
    public String deleteInquiry(@RequestParam("id") int id, HttpSession session) {
        if (isNotAdmin(session)) return "error";
        return new InquiryDAO().deleteInquiry(id) ? "success" : "fail";
    }

    // ── EDIT ABOUT ────────────────────────────────────────────────────
    @GetMapping("/edit-about")
    public String editAboutPage(HttpSession session, HttpServletRequest request) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        request.setAttribute("about", new AboutDAO().getAboutData());
        return "admin/edit_about";
    }

    @PostMapping("/save-about-full")
    @ResponseBody
    public String saveAboutFull(HttpServletRequest request) {
        About a = new About();
        a.setHeroTitle(request.getParameter("heroTitle"));
        a.setHeroSubtitle(request.getParameter("heroSubtitle"));
        a.setStory1(request.getParameter("story1"));
        a.setStory2(request.getParameter("story2"));
        a.setStory3(request.getParameter("story3"));
        a.setYear1(request.getParameter("year1"));   a.setTitle1(request.getParameter("title1")); a.setDesc1(request.getParameter("desc1"));
        a.setYear2(request.getParameter("year2"));   a.setTitle2(request.getParameter("title2")); a.setDesc2(request.getParameter("desc2"));
        a.setYear3(request.getParameter("year3"));   a.setTitle3(request.getParameter("title3")); a.setDesc3(request.getParameter("desc3"));
        a.setTeamName1(request.getParameter("teamName1")); a.setTeamRole1(request.getParameter("teamRole1")); a.setTeamBio1(request.getParameter("teamBio1"));
        a.setTeamName2(request.getParameter("teamName2")); a.setTeamRole2(request.getParameter("teamRole2")); a.setTeamBio2(request.getParameter("teamBio2"));
        a.setTeamName3(request.getParameter("teamName3")); a.setTeamRole3(request.getParameter("teamRole3")); a.setTeamBio3(request.getParameter("teamBio3"));
        return new AboutDAO().updateAbout(a) ? "success" : "fail";
    }

    // ── REPORTS ───────────────────────────────────────────────────────
    @GetMapping("/reports")
    public String reports(HttpSession session) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        return "admin/reports";
    }

    // ── STATUS UPDATES ────────────────────────────────────────────────
    @PostMapping("/update-podcast-status")
    @ResponseBody
    public String updateStatus(@RequestParam("id") int id, @RequestParam("status") String status) {
        return new PodcastDAO().updateStatus(id, status) ? "success" : "fail";
    }
    
 // ══════════════════════════════════════════════════════════════
 // ADD THESE METHODS TO AdminController.java
 // These handle admin podcast upload, edit page (GET), and save.
 // Also add /admin/edit-podcast GET mapping.
 // ══════════════════════════════════════════════════════════════

 // ── UPLOAD PODCAST PAGE (GET) ─────────────────────────────────────────────
 @GetMapping("/upload-podcast")
 public String showUploadPodcast(HttpSession session) {
     if (isNotAdmin(session)) return "redirect:/auth/login";
     return "admin/upload_podcast";
 }

//═══════════════════════════════════════════════════════════════════
//REPLACE these two methods in AdminController.java
//═══════════════════════════════════════════════════════════════════

//── SAVE PODCAST (Admin — published immediately) ──────────────────
@PostMapping("/save-podcast")
@ResponseBody
public String savePodcast(
      @RequestParam("title")                                                  String        title,
      @RequestParam(value = "description",  required = false)                 String        description,
      @RequestParam(value = "status",       defaultValue = "approved")        String        status,
      @RequestParam(value = "category",     defaultValue = "AI")              String        category,
      @RequestParam(value = "mediaType",    defaultValue = "audio")           String        mediaType,
      @RequestParam(value = "audioFile",    required = false)                 MultipartFile audioFile,
      @RequestParam(value = "videoFile",    required = false)                 MultipartFile videoFile,
      @RequestParam(value = "coverImage",   required = false)                 MultipartFile coverImage,
      HttpSession session) {

  if (isNotAdmin(session)) return "error:unauthorized";
  try {
      User userObj = (User) session.getAttribute("user");
      if (userObj == null) return "error:no_user_id";

      boolean hasAudio = audioFile != null && !audioFile.isEmpty();
      boolean hasVideo = videoFile != null && !videoFile.isEmpty();
      if (!hasAudio && !hasVideo) return "error:no_media_file";

      Podcast pod = new Podcast();
      pod.setTitle(title != null ? title.trim() : "");
      pod.setDescription(description != null ? description.trim() : "");
      pod.setStatus("approved");   // admin podcasts always approved immediately
      pod.setCategory(category);
      pod.setUserId(userObj.getId());

      if (hasAudio) {
          String dir = session.getServletContext().getRealPath("/") + "assets/audio/";
          new java.io.File(dir).mkdirs();
          String fn = System.currentTimeMillis() + "_" + audioFile.getOriginalFilename().replaceAll("\\s+", "_");
          audioFile.transferTo(new java.io.File(dir + fn));
          pod.setFilePath("assets/audio/" + fn);
          pod.setMediaType("audio");
      } else {
          String dir = session.getServletContext().getRealPath("/") + "assets/videos/";
          new java.io.File(dir).mkdirs();
          String fn = System.currentTimeMillis() + "_" + videoFile.getOriginalFilename().replaceAll("\\s+", "_");
          videoFile.transferTo(new java.io.File(dir + fn));
          pod.setFilePath("assets/videos/" + fn);
          pod.setMediaType("video");
      }

      if (coverImage != null && !coverImage.isEmpty()) {
          String coverDir = session.getServletContext().getRealPath("/") + "assets/podcast_covers/";
          new java.io.File(coverDir).mkdirs();
          String coverFn = System.currentTimeMillis() + "_" + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
          coverImage.transferTo(new java.io.File(coverDir + coverFn));
          pod.setCoverImage("assets/podcast_covers/" + coverFn);
      }

      return new PodcastDAO().savePodcast(pod) ? "success" : "fail";
  } catch (Exception e) { e.printStackTrace(); return "error:" + e.getMessage(); }
}

//── UPDATE PODCAST (POST) ─────────────────────────────────────────
@PostMapping("/update-podcast")
@ResponseBody
public String updatePodcast(
      @RequestParam("id")                                                     int           id,
      @RequestParam("title")                                                  String        title,
      @RequestParam(value = "description",   required = false)                String        description,
      @RequestParam(value = "category",      defaultValue = "AI")             String        category,
      @RequestParam(value = "status",        defaultValue = "approved")       String        status,
      @RequestParam(value = "coverImage",    required = false)                MultipartFile coverImage,
      @RequestParam(value = "existingCover", required = false)                String        existingCover,
      @RequestParam(value = "audioFile",     required = false)                MultipartFile audioFile,
      @RequestParam(value = "videoFile",     required = false)                MultipartFile videoFile,
      @RequestParam(value = "existingMedia", required = false)                String        existingMedia,
      HttpSession session) {

  if (isNotAdmin(session)) return "error:unauthorized";
  try {
      PodcastDAO dao = new PodcastDAO();
      Podcast existing = dao.getPodcastById(id);
      if (existing == null) return "error:not_found";

      Podcast pod = new Podcast();
      pod.setId(id);
      pod.setTitle(title != null ? title.trim() : "");
      pod.setDescription(description != null ? description.trim() : "");
      pod.setCategory(category);
      pod.setStatus(status);

      // Cover image
      if (coverImage != null && !coverImage.isEmpty()) {
          String coverDir = session.getServletContext().getRealPath("/") + "assets/podcast_covers/";
          new java.io.File(coverDir).mkdirs();
          String fn = System.currentTimeMillis() + "_" + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
          coverImage.transferTo(new java.io.File(coverDir + fn));
          pod.setCoverImage("assets/podcast_covers/" + fn);
      } else {
          pod.setCoverImage(existingCover);
      }

      // Media file — new audio upload takes priority, then new video, then keep existing
      if (audioFile != null && !audioFile.isEmpty()) {
          String dir = session.getServletContext().getRealPath("/") + "assets/audio/";
          new java.io.File(dir).mkdirs();
          String fn = System.currentTimeMillis() + "_" + audioFile.getOriginalFilename().replaceAll("\\s+", "_");
          audioFile.transferTo(new java.io.File(dir + fn));
          pod.setFilePath("assets/audio/" + fn);
          pod.setMediaType("audio");
      } else if (videoFile != null && !videoFile.isEmpty()) {
          String dir = session.getServletContext().getRealPath("/") + "assets/videos/";
          new java.io.File(dir).mkdirs();
          String fn = System.currentTimeMillis() + "_" + videoFile.getOriginalFilename().replaceAll("\\s+", "_");
          videoFile.transferTo(new java.io.File(dir + fn));
          pod.setFilePath("assets/videos/" + fn);
          pod.setMediaType("video");
      } else {
          // No new file — keep what was in DB
          pod.setFilePath(existingMedia != null ? existingMedia : existing.getFilePath());
          pod.setMediaType(existing.getMediaType() != null ? existing.getMediaType() : "audio");
      }

      return dao.updatePodcast(pod) ? "success" : "fail";
  } catch (Exception e) { e.printStackTrace(); return "error:" + e.getMessage(); }
}

 // ── EDIT PODCAST PAGE (GET) ───────────────────────────────────────────────
 @GetMapping("/edit-podcast")
 public String editPodcastPage(
         @RequestParam("id") int id,
         HttpSession session, Model model) {
     if (isNotAdmin(session)) return "redirect:/auth/login";
     com.thebloghub.model.Podcast pod = new PodcastDAO().getPodcastById(id);
     if (pod == null) return "redirect:/admin/manage-podcasts?error=not_found";
     model.addAttribute("podcast", pod);
     return "admin/edit_podcast";
 }

 // ── UPDATE PODCAST (POST) ─────────────────────────────────────────────────
	/*
	 * @PostMapping("/update-podcast")
	 * 
	 * @ResponseBody public String updatePodcast(
	 * 
	 * @RequestParam("id") int id,
	 * 
	 * @RequestParam("title") String title,
	 * 
	 * @RequestParam(value="description", required=false) String description,
	 * 
	 * @RequestParam(value="category", defaultValue="AI") String category,
	 * 
	 * @RequestParam(value="status", defaultValue="approved") String status,
	 * 
	 * @RequestParam(value="coverImage", required=false) MultipartFile coverImage,
	 * 
	 * @RequestParam(value="existingCover", required=false) String existingCover,
	 * 
	 * @RequestParam(value="audioFile", required=false) MultipartFile audioFile, //
	 * ADD
	 * 
	 * @RequestParam(value="existingAudio",required=false) String existingAudio, //
	 * ADD HttpSession session) {
	 * 
	 * if (isNotAdmin(session)) return "error:unauthorized"; try { PodcastDAO dao =
	 * new PodcastDAO(); Podcast existing = dao.getPodcastById(id); if (existing ==
	 * null) return "error:not_found";
	 * 
	 * Podcast pod = new Podcast(); pod.setId(id); pod.setTitle(title);
	 * pod.setDescription(description != null ? description.trim() : "");
	 * pod.setCategory(category); pod.setStatus(status);
	 * 
	 * if (coverImage != null && !coverImage.isEmpty()) { String coverDir =
	 * session.getServletContext().getRealPath("/") + "assets/podcast_covers/"; new
	 * java.io.File(coverDir).mkdirs(); String fn = System.currentTimeMillis() + "_"
	 * + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
	 * coverImage.transferTo(new java.io.File(coverDir + fn));
	 * pod.setCoverImage("assets/podcast_covers/" + fn); } else {
	 * pod.setCoverImage(existingCover); }
	 * 
	 * // Handle audio file replacement if (audioFile != null &&
	 * !audioFile.isEmpty()) { String audioDir =
	 * session.getServletContext().getRealPath("/") + "assets/audio/"; new
	 * java.io.File(audioDir).mkdirs(); String fn = System.currentTimeMillis() + "_"
	 * + audioFile.getOriginalFilename().replaceAll("\\s+", "_");
	 * audioFile.transferTo(new java.io.File(audioDir + fn));
	 * pod.setFilePath("assets/audio/" + fn); } else { pod.setFilePath(existingAudio
	 * != null ? existingAudio : existing.getFilePath()); }
	 * 
	 * return dao.updatePodcast(pod) ? "success" : "fail"; } catch (Exception e) {
	 * e.printStackTrace(); return "error:" + e.getMessage(); } }
	 */
 // Also update updatePodcast to include cover_image and category:
	/*
	 * public boolean updatePodcast(Podcast pod) { String sql =
	 * "UPDATE podcasts SET title=?, description=?, category=?, status=?, cover_image=? WHERE id=?"
	 * ; try (Connection con = DBConnection.getConnection(); PreparedStatement ps =
	 * con.prepareStatement(sql)) { ps.setString(1, pod.getTitle()); ps.setString(2,
	 * pod.getDescription()); ps.setString(3, pod.getCategory()); ps.setString(4,
	 * pod.getStatus()); ps.setString(5, pod.getCoverImage()); ps.setInt(6,
	 * pod.getId()); return ps.executeUpdate() > 0; } catch (Exception e) {
	 * e.printStackTrace(); return false; } }
	 */
 

    @PostMapping("/update-blog-status")
    @ResponseBody
    public String updateBlogStatus(@RequestParam("id") int id, @RequestParam("status") String status) {
        return new BlogDAO().updateBlogStatus(id, status) ? "success" : "fail";
    }

    @PostMapping("/update-resource-status")
    @ResponseBody
    public String updateResourceStatus(@RequestParam("id") int id, @RequestParam("status") String status) {
        return new ResourceDAO().updateStatus(id, status) ? "success" : "fail";
    }

    // ── MANAGE RESOURCES ──────────────────────────────────────────────
    @GetMapping("/manage-resources")
    public String manageResources(HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        model.addAttribute("resourceList", new ResourceDAO().getAllResources());
        return "admin/manage_resources";
    }

    // ── MANAGE PODCASTS ───────────────────────────────────────────────
    @GetMapping("/manage-podcasts")
    public String managePodcasts(HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        model.addAttribute("podcastList", new PodcastDAO().getAllPodcasts());
        return "admin/manage_podcasts";
    }

    // ── WRITE / SAVE BLOG ─────────────────────────────────────────────
    @GetMapping("/write-blog")
    public String writeBlogForm(
            @RequestParam(value = "id", required = false) Integer blogId,
            HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";

        // 🔥 If ?id= is provided, load that blog for edit mode
        if (blogId != null && blogId > 0) {
            Blog blog = new BlogDAO().getBlogById(blogId); // fetches any status (not just published)
            if (blog != null) {
                model.addAttribute("blog", blog);
            }
        }
        return "admin/write_blog";
    }

    @PostMapping("/save-blog")
    public String saveBlogAdmin(
            @RequestParam(value = "id",                required = false) Integer       blogId,
            @RequestParam("title")                                        String        title,
            @RequestParam("content")                                      String        content,
            @RequestParam(value = "category",          defaultValue = "Technology") String category,
            @RequestParam(value = "status",            defaultValue = "published")  String status,
            @RequestParam(value = "thumbnail",         required = false) MultipartFile thumbnail,
            @RequestParam(value = "existingThumbnail", required = false) String        existingThumbnail,
            @RequestParam(value = "videoFile",         required = false) MultipartFile videoFile,
            @RequestParam(value = "existingVideoFile", required = false) String        existingVideoFile,
            @RequestParam(value = "videoUrl",          required = false) String        videoUrl,
            @RequestParam(value = "galleryImages",     required = false) List<MultipartFile> galleryImages,
            @RequestParam(value = "keepGalleryImages", required = false) String        keepGalleryImages,
            HttpSession session) {

        if (isNotAdmin(session)) return "redirect:/auth/login";
        try {
            String uploadBase = session.getServletContext().getRealPath("/");
            Blog blog = new Blog();
            blog.setTitle(title.trim());
            blog.setContent(content.trim());
            blog.setCategory(category);
            blog.setStatus(status);
            blog.setAuthorEmail((String) session.getAttribute("userEmail"));

            // ── Thumbnail ────────────────────────────────────────────────────
            if (thumbnail != null && !thumbnail.isEmpty()) {
                String ext = thumbnail.getOriginalFilename()
                        .substring(thumbnail.getOriginalFilename().lastIndexOf('.') + 1).toLowerCase();
                if (!ext.matches("jpg|jpeg|png|webp"))
                    return "redirect:/admin/write-blog?error=invalid_thumb_type" + (blogId != null ? "&id=" + blogId : "");
                if (thumbnail.getSize() > 5 * 1024 * 1024)
                    return "redirect:/admin/write-blog?error=thumb_too_large" + (blogId != null ? "&id=" + blogId : "");
                String dir = uploadBase + "assets" + File.separator + "thumbnails" + File.separator;
                new File(dir).mkdirs();
                String fn = System.currentTimeMillis() + "_" + thumbnail.getOriginalFilename().replaceAll("\s+", "_");
                thumbnail.transferTo(new File(dir + fn));
                blog.setThumbnail("assets/thumbnails/" + fn);
            } else if (existingThumbnail != null && !existingThumbnail.isEmpty()) {
                blog.setThumbnail(existingThumbnail);
            }

            // ── Video file ────────────────────────────────────────────────────
            if (videoFile != null && !videoFile.isEmpty()) {
                if (videoFile.getSize() > 200 * 1024 * 1024)
                    return "redirect:/admin/write-blog?error=video_too_large" + (blogId != null ? "&id=" + blogId : "");
                String dir = uploadBase + "assets" + File.separator + "videos" + File.separator;
                new File(dir).mkdirs();
                String fn = System.currentTimeMillis() + "_" + videoFile.getOriginalFilename().replaceAll("\s+", "_");
                videoFile.transferTo(new File(dir + fn));
                blog.setVideoFile("assets/videos/" + fn);
                blog.setVideoUrl(null);                     // file wins over URL
            } else if (videoUrl != null && !videoUrl.trim().isEmpty()) {
                blog.setVideoUrl(videoUrl.trim());
                blog.setVideoFile(existingVideoFile != null && !existingVideoFile.isEmpty() ? existingVideoFile : null);
            } else if (existingVideoFile != null && !existingVideoFile.isEmpty()) {
                blog.setVideoFile(existingVideoFile);       // keep existing video in edit mode
            }

            // ── Gallery images ────────────────────────────────────────────────
            java.util.List<String> galleryPaths = new java.util.ArrayList<>();
            // kept existing paths from edit mode
            if (keepGalleryImages != null && !keepGalleryImages.trim().isEmpty()) {
                for (String p : keepGalleryImages.split(",")) {
                    if (!p.trim().isEmpty()) galleryPaths.add(p.trim());
                }
            }
            // newly uploaded photos
            if (galleryImages != null) {
                String dir = uploadBase + "assets" + File.separator + "gallery" + File.separator;
                new File(dir).mkdirs();
                for (MultipartFile img : galleryImages) {
                    if (img == null || img.isEmpty()) continue;
                    if (img.getSize() > 5 * 1024 * 1024) continue;   // skip oversized silently
                    String fn = System.currentTimeMillis() + "_" + img.getOriginalFilename().replaceAll("\s+", "_");
                    img.transferTo(new File(dir + fn));
                    galleryPaths.add("assets/gallery/" + fn);
                }
            }
            if (!galleryPaths.isEmpty()) {
                blog.setGalleryImages(String.join(",", galleryPaths));
            }

            // ── Save / Update ────────────────────────────────────────────────
            BlogDAO dao = new BlogDAO();
            boolean ok;
            if (blogId != null && blogId > 0) {
                blog.setId(blogId);
                if (blog.getThumbnail() == null) {
                    Blog existing = dao.getBlogById(blogId);
                    if (existing != null) blog.setThumbnail(existing.getThumbnail());
                }
                ok = dao.updateBlog(blog);
            } else {
                ok = dao.saveBlog(blog);
            }
            return ok ? "redirect:/admin/manage-blogs?success=saved"
                      : "redirect:/admin/write-blog?error=save_failed" + (blogId != null ? "&id=" + blogId : "");
        } catch (Exception e) {
            e.printStackTrace();
            return "redirect:/admin/write-blog?error=" + e.getMessage() + (blogId != null ? "&id=" + blogId : "");
        }
    }

   
    @PostMapping("/delete-resource")
    @ResponseBody
    public String deleteResource(@RequestParam("id") int id, HttpSession session) {
        if (isNotAdmin(session)) return "error";
        return new ResourceDAO().deleteResource(id) ? "success" : "fail";
    }

    @PostMapping("/publish-blog")
    @ResponseBody
    public String adminPublishBlog(
            @RequestParam("title") String title, @RequestParam("content") String content,
            @RequestParam(value = "category", defaultValue = "Technology") String category,
            @RequestParam(value = "status",   defaultValue = "published")  String status,
            @RequestParam(value = "thumbnail", required = false) MultipartFile thumbnail,
            HttpSession session) {

        if (isNotAdmin(session)) return "error";
        Blog blog = new Blog();
        blog.setTitle(title); blog.setContent(content); blog.setCategory(category);
        blog.setStatus(status); blog.setAuthorEmail((String) session.getAttribute("userEmail"));
        if (thumbnail != null && !thumbnail.isEmpty()) {
            try {
                String uploadPath = session.getServletContext().getRealPath("/") + "assets/thumbnails/";
                new File(uploadPath).mkdirs();
                String fileName = System.currentTimeMillis() + "_" + thumbnail.getOriginalFilename();
                thumbnail.transferTo(new File(uploadPath + fileName));
                blog.setThumbnail("assets/thumbnails/" + fileName);
            } catch (Exception e) { e.printStackTrace(); }
        }
        return new BlogDAO().saveBlog(blog) ? "success" : "fail";
    }
    
    // ── UPLOAD RESOURCE PAGE (GET) ────────────────────────────────────────
    @GetMapping("/upload-resource")
    public String showUploadResource(
            @RequestParam(value = "edit", required = false) Integer editId,
            HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
 
        // If ?edit=ID is provided, load existing resource for editing
        if (editId != null && editId > 0) {
            Resource res = new ResourceDAO().getResourceById(editId);
            if (res == null) return "redirect:/admin/manage-resources?error=not_found";
            model.addAttribute("resource", res);
            return "admin/edit_resource";   // <-- reuse edit page
        }
        return "admin/upload-resource";
    }
 
    // ── SAVE RESOURCE (Admin — published immediately) ─────────────────────
    @PostMapping("/save-resource")
    @ResponseBody
    public String adminSaveResource(
            @RequestParam("title")                                                  String        title,
            @RequestParam(value = "description",  required = false)                 String        description,
            @RequestParam(value = "type",         defaultValue = "PDF")             String        type,
            @RequestParam(value = "externalUrl",  required = false)                 String        externalUrl,
            @RequestParam(value = "visibility",   defaultValue = "public")          String        visibility,
            @RequestParam(value = "coverImage",   required = false)                 MultipartFile coverImage,
            @RequestParam(value = "resourceFile", required = false)                 MultipartFile resourceFile,
            HttpSession session) {
 
        if (isNotAdmin(session)) return "error:unauthorized";
        try {
            User userObj = (User) session.getAttribute("user");
            if (userObj == null) return "error:no_user_id";
 
            Resource res = new Resource();
            res.setTitle(title != null ? title.trim() : "");
            res.setDescription(description != null ? description.trim() : "");
            res.setType(type);
            res.setExternalUrl(externalUrl != null ? externalUrl.trim() : "");
            res.setVisibility(visibility);
            res.setStatus("approved");   // Admin resources always approved immediately
            res.setUserId(userObj.getId());
 
            // Cover image
            if (coverImage != null && !coverImage.isEmpty()) {
                String uploadDir = session.getServletContext().getRealPath("/") + "assets/resources/covers/";
                new File(uploadDir).mkdirs();
                String fn = System.currentTimeMillis() + "_" + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
                coverImage.transferTo(new File(uploadDir + fn));
                res.setCoverImage("assets/resources/covers/" + fn);
            }
 
            // Resource file
            if (resourceFile != null && !resourceFile.isEmpty()) {
                String uploadDir = session.getServletContext().getRealPath("/") + "assets/resources/files/";
                new File(uploadDir).mkdirs();
                String fn = System.currentTimeMillis() + "_" + resourceFile.getOriginalFilename().replaceAll("\\s+", "_");
                resourceFile.transferTo(new File(uploadDir + fn));
                res.setFilePath("assets/resources/files/" + fn);
                if (res.getExternalUrl() == null || res.getExternalUrl().isEmpty())
                    res.setExternalUrl("assets/resources/files/" + fn);
            }
 
            return new ResourceDAO().saveResource(res) ? "success" : "fail";
        } catch (Exception e) {
            e.printStackTrace();
            return "error:" + e.getMessage();
        }
    }
 
    // ── EDIT RESOURCE PAGE (GET) ──────────────────────────────────────────
    @GetMapping("/edit-resource")
    public String adminEditResourcePage(
            @RequestParam("id") int id,
            HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        Resource res = new ResourceDAO().getResourceById(id);
        if (res == null) return "redirect:/admin/manage-resources?error=not_found";
        model.addAttribute("resource", res);
        return "admin/edit_resource";
    }
 
    // ── UPDATE RESOURCE (POST — Admin can set any status) ─────────────────
    @PostMapping("/update-resource-full")
    @ResponseBody
    public String adminUpdateResourceFull(
            @RequestParam("id")                                                     int           resId,
            @RequestParam("title")                                                  String        title,
            @RequestParam(value = "description",  required = false)                 String        description,
            @RequestParam(value = "type",         defaultValue = "PDF")             String        type,
            @RequestParam(value = "externalUrl",  required = false)                 String        externalUrl,
            @RequestParam(value = "visibility",   defaultValue = "public")          String        visibility,
            @RequestParam(value = "status",       defaultValue = "approved")        String        status,
            @RequestParam(value = "coverImage",   required = false)                 MultipartFile coverImage,
            @RequestParam(value = "resourceFile", required = false)                 MultipartFile resourceFile,
            @RequestParam(value = "existingCover",required = false)                 String        existingCover,
            @RequestParam(value = "existingFile", required = false)                 String        existingFile,
            HttpSession session) {
 
        if (isNotAdmin(session)) return "error:unauthorized";
        try {
            ResourceDAO dao = new ResourceDAO();
            Resource existing = dao.getResourceById(resId);
            if (existing == null) return "error:not_found";
 
            Resource res = new Resource();
            res.setId(resId);
            res.setTitle(title != null ? title.trim() : "");
            res.setDescription(description != null ? description.trim() : "");
            res.setType(type);
            res.setExternalUrl(externalUrl != null ? externalUrl.trim() : "");
            res.setVisibility(visibility);
            res.setStatus(status);   // Admin sets status directly — no forced "pending"
 
            // Handle cover image
            if (coverImage != null && !coverImage.isEmpty()) {
                String uploadDir = session.getServletContext().getRealPath("/") + "assets/resources/covers/";
                new File(uploadDir).mkdirs();
                String fn = System.currentTimeMillis() + "_" + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
                coverImage.transferTo(new File(uploadDir + fn));
                res.setCoverImage("assets/resources/covers/" + fn);
            } else {
                res.setCoverImage(existingCover);
            }
 
            // Handle resource file
            if (resourceFile != null && !resourceFile.isEmpty()) {
                String uploadDir = session.getServletContext().getRealPath("/") + "assets/resources/files/";
                new File(uploadDir).mkdirs();
                String fn = System.currentTimeMillis() + "_" + resourceFile.getOriginalFilename().replaceAll("\\s+", "_");
                resourceFile.transferTo(new File(uploadDir + fn));
                res.setFilePath("assets/resources/files/" + fn);
                if (res.getExternalUrl() == null || res.getExternalUrl().isEmpty())
                    res.setExternalUrl("assets/resources/files/" + fn);
            } else {
                res.setFilePath(existingFile);
            }
 
            return dao.updateResourceFull(res) ? "success" : "fail";
        } catch (Exception e) {
            e.printStackTrace();
            return "error:" + e.getMessage();
        }
    }


    // Add these two methods alongside edit-about:
    @GetMapping("/edit-contact")
    public String editContactPage(HttpSession session, Model model) {
        if (isNotAdmin(session)) return "redirect:/auth/login";
        model.addAttribute("contact", new ContactInfoDAO().getContactInfo());
        return "admin/edit_contact";
    }

    @PostMapping("/save-contact")
    @ResponseBody
    public String saveContact(HttpServletRequest request, HttpSession session) {
        if (isNotAdmin(session)) return "error:unauthorized";
        ContactInfo c = new ContactInfo();
        c.setHeroTitle(request.getParameter("heroTitle"));
        c.setHeroSubtitle(request.getParameter("heroSubtitle"));
        c.setAddress(request.getParameter("address"));
        c.setEmail(request.getParameter("email"));
        c.setPhone(request.getParameter("phone"));
        c.setWorkingHours(request.getParameter("workingHours"));
        c.setFaq1Question(request.getParameter("faq1Question"));
        c.setFaq1Answer(request.getParameter("faq1Answer"));
        c.setFaq2Question(request.getParameter("faq2Question"));
        c.setFaq2Answer(request.getParameter("faq2Answer"));
        c.setFaq3Question(request.getParameter("faq3Question"));
        c.setFaq3Answer(request.getParameter("faq3Answer"));
        c.setFaq4Question(request.getParameter("faq4Question"));
        c.setFaq4Answer(request.getParameter("faq4Answer"));
        return new ContactInfoDAO().updateContactInfo(c) ? "success" : "fail";
    }
}