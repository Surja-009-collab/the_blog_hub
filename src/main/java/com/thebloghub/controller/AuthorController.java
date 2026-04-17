package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.File;
import java.util.List;

import com.thebloghub.dao.AboutDAO;
import com.thebloghub.dao.BlogDAO;
import com.thebloghub.dao.InquiryDAO;
import com.thebloghub.dao.PodcastDAO;
import com.thebloghub.dao.ResourceDAO;
import com.thebloghub.dao.UserDAO;
import com.thebloghub.model.About;
import com.thebloghub.model.Blog;
import com.thebloghub.model.Inquiry;
import com.thebloghub.model.Podcast;
import com.thebloghub.model.Resource;
import com.thebloghub.model.User;
import com.thebloghub.dao.InteractionDAO;
import com.thebloghub.model.Comment;
import com.thebloghub.dao.ContactInfoDAO;

@Controller
@RequestMapping("/author")
public class AuthorController {

    private boolean isNotLoggedIn(HttpSession session) {
        if (session.getAttribute("userEmail") == null) return true;
        String role = (String) session.getAttribute("userRole");
        return role == null || (!role.equals("author") && !role.equals("admin") && !role.equals("user"));
    }

    private String getUploadDir(HttpSession session, String subFolder) {
        String path = session.getServletContext().getRealPath("/") + "assets/" + subFolder + "/";
        new File(path).mkdirs();
        return path;
    }

    private Integer resolveUserId(HttpSession session) {
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) {
            User u = (User) session.getAttribute("user");
            if (u != null) userId = u.getId();
        }
        return userId != null ? userId : 0;
    }

    // ── NAVIGATION ────────────────────────────────────────────────────
 // ── REPLACE your existing home() method with this ──────────────────────
    @GetMapping("/home")
    public String authorHome(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login?error=please_login";
 
        com.thebloghub.dao.BlogDAO blogDAO = new com.thebloghub.dao.BlogDAO();
        com.thebloghub.dao.InteractionDAO iDao = new com.thebloghub.dao.InteractionDAO();
 
        java.util.List<com.thebloghub.model.Blog> blogs = blogDAO.getPublishedBlogs();
        if (blogs.size() > 6) blogs = blogs.subList(0, 6);
 
        Integer userId = resolveUserId(session);
        for (com.thebloghub.model.Blog b : blogs) {
            b.setLikes(iDao.getLikeCount(b.getId(), "blog"));
            if (userId != 0) {
                b.setLikedByCurrentUser(iDao.isLikedByUser(userId, b.getId(), "blog"));
            }
        }
 
        model.addAttribute("blogs", blogs);
        return "author/home";
    }

 // ── REPLACE your existing explore() method with this ──────────────────
    @GetMapping("/explore")
    public String explore(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
 
        // Author can see all published blogs (same as visitor/viewer)
        com.thebloghub.dao.BlogDAO blogDAO = new com.thebloghub.dao.BlogDAO();
        com.thebloghub.dao.InteractionDAO iDao = new com.thebloghub.dao.InteractionDAO();
 
        java.util.List<com.thebloghub.model.Blog> blogs = blogDAO.getPublishedBlogs();
        Integer userId = resolveUserId(session);
 
        for (com.thebloghub.model.Blog b : blogs) {
            b.setLikes(iDao.getLikeCount(b.getId(), "blog"));
            if (userId != 0) {
                b.setLikedByCurrentUser(iDao.isLikedByUser(userId, b.getId(), "blog"));
            }
        }
 
        model.addAttribute("blogs", blogs);
        model.addAttribute("selectedCategory", "All");
        return "author/explore"; 
    }
    

    @GetMapping("/podcasts")
    public String podcastsPage(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
    
        com.thebloghub.dao.PodcastDAO podDAO = new com.thebloghub.dao.PodcastDAO();
        com.thebloghub.dao.InteractionDAO iDao = new com.thebloghub.dao.InteractionDAO();
    
        java.util.List<com.thebloghub.model.Podcast> podcasts = podDAO.getApprovedPodcasts();
        Integer userId = resolveUserId(session);
    
        for (com.thebloghub.model.Podcast p : podcasts) {
            p.setLikes(iDao.getLikeCount(p.getId(), "podcast"));
            if (userId != 0) {
                p.setLikedByCurrentUser(iDao.isLikedByUser(userId, p.getId(), "podcast"));
            }
        }
    
        model.addAttribute("podcasts", podcasts);
        return "author/podcasts";
    }
    
 // ═══════════════════════════════════════════════════════
 // ADD THESE TWO METHODS TO AuthorController.java
 // Place them near the other podcast methods (my-podcasts, , delete-podcast)
 // ═══════════════════════════════════════════════════════

 // ── EDIT PODCAST PAGE (GET) ─────────────────────────────────────────────
 @GetMapping("/edit-podcast")
 public String showEditPodcast(
         @RequestParam("id") int id,
         HttpSession session, Model model) {
     if (isNotLoggedIn(session)) return "redirect:/auth/login";

     PodcastDAO dao = new PodcastDAO();
     Podcast pod = dao.getPodcastById(id);
     if (pod == null) return "redirect:/author/my-podcasts?error=not_found";

     // Security: author can only edit their own podcasts
     Integer myId = resolveUserId(session);
     if (pod.getUserId() != myId) return "redirect:/author/my-podcasts?error=not_yours";

     model.addAttribute("podcast", pod);
     return "author/edit_podcast";
 }

 // ── UPDATE PODCAST (POST) ────────────────────────────────────────────────
 @PostMapping("/update-podcast")
 @ResponseBody
 public String updateAuthorPodcast(
         @RequestParam("id")                                                    int           id,
         @RequestParam("title")                                                 String        title,
         @RequestParam(value = "description",  required = false)                String        description,
         @RequestParam(value = "category",     defaultValue = "AI")             String        category,
         @RequestParam(value = "status",       defaultValue = "pending")        String        status,
         @RequestParam(value = "mediaType",    defaultValue = "audio")          String        mediaType,  // ← ADDED
         @RequestParam(value = "coverImage",   required = false)                MultipartFile coverImage,
         @RequestParam(value = "existingCover",required = false)                String        existingCover,
         @RequestParam(value = "audioFile",    required = false)                MultipartFile audioFile,
         @RequestParam(value = "existingAudio",required = false)                String        existingAudio,
         HttpSession session) {

     if (isNotLoggedIn(session)) return "error:unauthorized";

     try {
         PodcastDAO dao = new PodcastDAO();
         Podcast existing = dao.getPodcastById(id);
         if (existing == null) return "error:not_found";

         Integer myId = resolveUserId(session);
         if (existing.getUserId() != myId) return "error:not_yours";

         Podcast pod = new Podcast();
         pod.setId(id);
         pod.setTitle(title);
         pod.setDescription(description != null ? description.trim() : "");
         pod.setCategory(category);
         pod.setStatus("approved".equalsIgnoreCase(status) ? "pending" : status);

         // ── Preserve mediaType from hidden field (sent by edit form) ──
         // Fallback to existing DB value if param is blank
         String resolvedType = (mediaType != null && !mediaType.isEmpty())
                               ? mediaType : existing.getMediaType();
         if (resolvedType == null || resolvedType.isEmpty()) resolvedType = "audio";
         pod.setMediaType(resolvedType);   // ← FIX: always set media type

         // Handle cover image
         if (coverImage != null && !coverImage.isEmpty()) {
             String coverDir = session.getServletContext().getRealPath("/") + "assets/podcast_covers/";
             new java.io.File(coverDir).mkdirs();
             String fn = System.currentTimeMillis() + "_" + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
             coverImage.transferTo(new java.io.File(coverDir + fn));
             pod.setCoverImage("assets/podcast_covers/" + fn);
         } else {
             pod.setCoverImage(existingCover);
         }

         // Handle media file replacement — save to correct folder based on type
         if (audioFile != null && !audioFile.isEmpty()) {
             String subFolder = "video".equalsIgnoreCase(resolvedType) ? "videos" : "audio";
             String mediaDir  = session.getServletContext().getRealPath("/") + "assets/" + subFolder + "/";
             new java.io.File(mediaDir).mkdirs();
             String fn = System.currentTimeMillis() + "_" + audioFile.getOriginalFilename().replaceAll("\\s+", "_");
             audioFile.transferTo(new java.io.File(mediaDir + fn));
             pod.setFilePath("assets/" + subFolder + "/" + fn);
         } else {
             pod.setFilePath(existingAudio != null ? existingAudio : existing.getFilePath());
         }

         return dao.updatePodcast(pod) ? "success" : "fail";
     } catch (Exception e) {
         e.printStackTrace();
         return "error:" + e.getMessage();
     }
 }

    // ── DASHBOARD — fully dynamic ──────────────────────────────────────
    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";

        String email  = (String) session.getAttribute("userEmail");
        BlogDAO blogDAO = new BlogDAO();
        PodcastDAO podDAO = new PodcastDAO();
        ResourceDAO resDAO = new ResourceDAO();
        Integer userId = resolveUserId(session);

        // ── Per-author stats ───────────────────────────────────────────
        List<Blog> myBlogs = blogDAO.getBlogsByAuthor(email);
        int totalBlogs = myBlogs.size();

        // Total views across all author's blogs
        long totalViews = myBlogs.stream().mapToLong(Blog::getViews).sum();

        // Podcast count for this author
        List<Podcast> myPods = (userId != 0) ? podDAO.getPodcastsByUserId(userId) : new java.util.ArrayList<>();
        int totalPods = myPods.size();

        // Resource count for this author
        List<Resource> myRes = resDAO.getResourcesByUserId(userId);
        int totalResources = myRes.size();

        // Pending blog count (blogs awaiting admin approval)
        int pendingCount = blogDAO.getPendingCountByAuthor(email);

        // ── Recent 5 blogs for activity table ─────────────────────────
        List<Blog> recentBlogs = myBlogs.size() > 5 ? myBlogs.subList(0, 5) : myBlogs;

        // ── Put into model ─────────────────────────────────────────────
        model.addAttribute("totalBlogs",     totalBlogs);
        model.addAttribute("totalViews",     totalViews);
        model.addAttribute("totalPods",      totalPods);
        model.addAttribute("totalResources", totalResources);
        model.addAttribute("pendingCount",   pendingCount);
        model.addAttribute("recentBlogs",    recentBlogs);

        // Also keep in session for navbar badge
        session.setAttribute("pendingCount", pendingCount);

        return "author/dashboard";
    }

    // ── BLOG MANAGEMENT ───────────────────────────────────────────────
    @GetMapping("/my-blogs")
    public String myBlogs(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
        model.addAttribute("blogs", new BlogDAO().getBlogsByAuthor((String) session.getAttribute("userEmail")));
        return "author/my_blogs";
    }

 // ── WRITE / EDIT BLOG ─────────────────────────────────────────────
    @GetMapping("/write-blog")
    public String showWriteForm(
            @RequestParam(value = "id", required = false) Integer blogId,
            HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";

        // 🔥 FIX: if ?id=X is in URL, load that blog so JSP can pre-fill the form
        if (blogId != null && blogId > 0) {
            Blog blog = new BlogDAO().getBlogById(blogId);
            if (blog != null) {
                // Security: author can only edit their own blogs
                String myEmail = (String) session.getAttribute("userEmail");
                if (!blog.getAuthorEmail().equals(myEmail)) {
                    return "redirect:/author/my-blogs?error=not_yours";
                }
                model.addAttribute("blog", blog);
            }
        }
        return "author/write_blog";
    }

 // ══════════════════════════════════════════════════════════════
 // PROBLEM (Image 3): /author/publish-blog shows raw text
 //   "redirect:/author/my-blogs?status=updated"
 //   instead of actually redirecting.
 //
 // ROOT CAUSE: The method has @ResponseBody which means Spring
 //   treats the return String as response body text, not a redirect.
 //
 // FIX: Remove @ResponseBody and change return type behavior.
 //   The method should NOT be @ResponseBody — it should return
 //   a redirect string that Spring MVC handles as a redirect.
 // ══════════════════════════════════════════════════════════════

 // In AuthorController.java — REPLACE the entire publishBlog method with this:

 // ══════════════════════════════════════════════════════════════
 // AuthorController.java
 // REPLACE your existing publishBlog() method with this version.
 // Handles:
 //   - thumbnail upload (required)
 //   - video FILE upload (optional, MP4/WebM/MOV, saves to assets/videos/)
 //   - video URL        (optional, used only when no file uploaded)
 //   - gallery images   (required min 3, max 10, saves to assets/gallery/)
 //   - edit mode: merges/keeps existing gallery, keeps existing video if no new one
 // ══════════════════════════════════════════════════════════════

     @PostMapping("/publish-blog")
     public String publishBlog(
             @RequestParam(value = "id",                required = false) Integer         blogId,
             @RequestParam("title")                                        String          title,
             @RequestParam("content")                                      String          content,
             @RequestParam(value = "category",          required = false, defaultValue = "Technology") String category,
             @RequestParam(value = "status",            required = false, defaultValue = "pending")    String status,
             @RequestParam(value = "thumbnail",         required = false) MultipartFile   thumbnail,
             @RequestParam(value = "videoFile",         required = false) MultipartFile   videoFile,
             @RequestParam(value = "videoUrl",          required = false) String          videoUrl,
             @RequestParam(value = "galleryImages",     required = false) MultipartFile[] galleryImages,
             @RequestParam(value = "keepGalleryImages", required = false) String          keepGalleryImages,
             HttpSession session) {

         if (isNotLoggedIn(session)) return "redirect:/auth/login";

         Blog blog = new Blog();
         blog.setTitle(title);
         blog.setContent(content);
         blog.setCategory(category);
         blog.setStatus(status);
         blog.setAuthorEmail((String) session.getAttribute("userEmail"));

         // ── Thumbnail ─────────────────────────────────────────────
         if (thumbnail != null && !thumbnail.isEmpty()) {
             try {
                 String uploadPath = getUploadDir(session, "thumbnails");
                 String fileName   = System.currentTimeMillis() + "_"
                                     + thumbnail.getOriginalFilename().replaceAll("\\s+", "_");
                 thumbnail.transferTo(new File(uploadPath + fileName));
                 blog.setThumbnail("assets/thumbnails/" + fileName);
             } catch (Exception e) { e.printStackTrace(); }
         }

         // ── Video File ────────────────────────────────────────────
         // Priority: uploaded file > URL (URL is ignored if a file was uploaded)
         if (videoFile != null && !videoFile.isEmpty()) {
             try {
                 String uploadPath = getUploadDir(session, "videos");
                 String fileName   = System.currentTimeMillis() + "_"
                                     + videoFile.getOriginalFilename().replaceAll("\\s+", "_");
                 videoFile.transferTo(new File(uploadPath + fileName));
                 blog.setVideoFile("assets/videos/" + fileName);
                 blog.setVideoUrl(null); // clear URL if file provided
             } catch (Exception e) { e.printStackTrace(); }
         } else if (videoUrl != null && !videoUrl.trim().isEmpty()) {
             blog.setVideoUrl(videoUrl.trim());
             blog.setVideoFile(null);
         }

         // ── Gallery Images ────────────────────────────────────────
         StringBuilder galleryPaths = new StringBuilder();

         // Start with images the author chose to keep (edit mode)
         if (keepGalleryImages != null && !keepGalleryImages.trim().isEmpty()) {
             galleryPaths.append(keepGalleryImages.trim());
         }

         // Append newly uploaded images
         if (galleryImages != null) {
             String galleryDir = getUploadDir(session, "gallery");
             for (MultipartFile img : galleryImages) {
                 if (img == null || img.isEmpty()) continue;
                 try {
                     String fileName = System.currentTimeMillis() + "_"
                                       + img.getOriginalFilename().replaceAll("\\s+", "_");
                     img.transferTo(new File(galleryDir + fileName));
                     if (galleryPaths.length() > 0) galleryPaths.append(",");
                     galleryPaths.append("assets/gallery/").append(fileName);
                 } catch (Exception e) { e.printStackTrace(); }
             }
         }

         if (galleryPaths.length() > 0) {
             blog.setGalleryImages(galleryPaths.toString());
         }

         BlogDAO dao = new BlogDAO();

         if (blogId != null && blogId > 0) {
             // ── UPDATE ───────────────────────────────────────────
             Blog existing = dao.getBlogById(blogId);
             if (existing != null) {
                 // Keep old thumbnail if none uploaded
                 if (blog.getThumbnail() == null) blog.setThumbnail(existing.getThumbnail());
                 // Keep old video if author didn't supply a new file or URL
                 if (blog.getVideoFile() == null && blog.getVideoUrl() == null) {
                     blog.setVideoFile(existing.getVideoFile());
                     blog.setVideoUrl(existing.getVideoUrl());
                 }
                 // If gallery is completely empty (all removed, none added), keep as null
             }
             blog.setId(blogId);
             return dao.updateBlog(blog)
                 ? "redirect:/author/my-blogs?status=updated"
                 : "redirect:/author/my-blogs?error=update_failed";
         }

         // ── INSERT ────────────────────────────────────────────────
         return dao.saveBlog(blog)
             ? "redirect:/author/my-blogs?status=published"
             : "redirect:/author/my-blogs?error=publish_failed";
     }

 // ══════════════════════════════════════════════════════════════
 // ALSO: The write blog form must submit to /author/publish-blog
 // with enctype="multipart/form-data" and method="POST"
 // Make sure your write_blog.jsp form is set up like this:
 //
 // <form action="${pageContext.request.contextPath}/author/publish-blog"
//        method="POST" enctype="multipart/form-data">
 //   <input type="hidden" name="id" value="${blog.id}"> (for edit mode)
 //   <input name="title"> <textarea name="content">
 //   <select name="category"> <select name="status">
 //   <input type="file" name="thumbnail">
 //   <button type="submit">Save</button>
 // </form>
 // ══════════════════════════════════════════════════════════════

    @GetMapping("/delete-blog")
    @ResponseBody
    public String deleteBlog(@RequestParam("id") int id, HttpSession session) {
        if (isNotLoggedIn(session)) return "error";
        return new BlogDAO().deleteBlog(id) ? "success" : "fail";
    }

    @GetMapping("/blog/{id}")
    public String blogDetails(@PathVariable("id") int id,
                              HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
     
        BlogDAO blogDao          = new BlogDAO();
        InteractionDAO iDao = new InteractionDAO();
     
        Blog blog = blogDao.getPublishedBlogById(id);
        if (blog == null) return "redirect:/author/explore";
     
        String sessionKey = "viewedBlogsAuthor";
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
     
        Integer userId = resolveUserId(session);
        int uid = userId != null ? userId : 0;
     
        int likeCount   = iDao.getLikeCount(id, "blog");
        boolean isLiked = uid > 0 && iDao.isLikedByUser(uid, id, "blog");
     
        // ── FIX: pass userId so likedByCurrentUser is set on each comment ──
        java.util.List<com.thebloghub.model.Comment> comments =
            iDao.getComments(id, "blog", uid);
     
        java.util.List<Blog> related = blogDao.getRelatedBlogs(id, blog.getCategory());
     
        model.addAttribute("blog",         blog);
        model.addAttribute("likeCount",    likeCount);
        model.addAttribute("isLiked",      isLiked);
        model.addAttribute("comments",     comments);
        // Count top-level comments + all nested replies
        int totalCommentCount = 0;
        for (com.thebloghub.model.Comment c : comments) {
            totalCommentCount++;
            totalCommentCount += c.getReplies().size();
        }
        model.addAttribute("commentCount", totalCommentCount);
        model.addAttribute("related",      related);
        return "author/blog_details";
    }

    // ── PODCAST MANAGEMENT ────────────────────────────────────────────
    @GetMapping("/my-podcasts")
    public String myPodcasts(HttpSession session, Model model) {
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) return "redirect:/auth/login";
        model.addAttribute("podcasts", new PodcastDAO().getPodcastsByUserId(userId));
        return "author/author_podcasts";
    }

    @GetMapping("/upload_podcast")
    public String showUploadPodcast(HttpSession session) {
        if (session.getAttribute("userEmail") == null) return "redirect:/auth/login";
        return "author/upload_podcast";
    }
 // ═══════════════════════════════════════════════════════════════
 // REPLACE your existing savePodcast() method in AuthorController.java
 // Supports both audio and video uploads — only one is accepted per submit.
 // ═══════════════════════════════════════════════════════════════

 @PostMapping("/save-podcast")
 public String savePodcast(
         @RequestParam("title")                                              String        title,
         @RequestParam(value = "description",  required = false)             String        description,
         @RequestParam(value = "category",     defaultValue = "AI")          String        category,
         @RequestParam(value = "status",       defaultValue = "pending")     String        status,
         @RequestParam(value = "mediaType",    defaultValue = "")            String        mediaType,
         @RequestParam(value = "audioFile",    required = false)             MultipartFile audioFile,
         @RequestParam(value = "videoFile",    required = false)             MultipartFile videoFile,
         @RequestParam(value = "coverImage",   required = false)             MultipartFile coverImage,
         HttpSession session) {

     Integer userId = resolveUserId(session);
     if (userId == 0) return "redirect:/auth/login?error=session_expired";

     // Determine which file was uploaded
     boolean hasAudio = audioFile != null && !audioFile.isEmpty();
     boolean hasVideo = videoFile != null && !videoFile.isEmpty();

     // Exactly one must be provided
     if (!hasAudio && !hasVideo) {
         return "redirect:/author/my-podcasts?error=no_file";
     }

     try {
         Podcast pod = new Podcast();
         pod.setTitle(title != null ? title.trim() : "");
         pod.setDescription(description != null ? description.trim() : "");
         pod.setCategory(category);
         pod.setStatus(status);   // "pending" or "draft"
         pod.setUserId(userId);

         if (hasAudio) {
             // ── Save audio file under assets/audio/ ──────────────────
             String audioFn = System.currentTimeMillis() + "_"
                              + audioFile.getOriginalFilename().replaceAll("\\s+", "_");
             audioFile.transferTo(new java.io.File(getUploadDir(session, "audio") + audioFn));
             pod.setFilePath("assets/audio/" + audioFn);
             pod.setMediaType("audio");   // ← FIX: explicitly set media type
         } else {
             // ── Save video file under assets/videos/ ──────────────────
             String videoFn = System.currentTimeMillis() + "_"
                              + videoFile.getOriginalFilename().replaceAll("\\s+", "_");
             videoFile.transferTo(new java.io.File(getUploadDir(session, "videos") + videoFn));
             pod.setFilePath("assets/videos/" + videoFn);
             pod.setMediaType("video");   // ← FIX: explicitly set media type
         }

         // ── Cover image (optional but validated in JSP) ────────────────
         if (coverImage != null && !coverImage.isEmpty()) {
             String coverFn = System.currentTimeMillis() + "_"
                              + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
             coverImage.transferTo(new java.io.File(getUploadDir(session, "podcast_covers") + coverFn));
             pod.setCoverImage("assets/podcast_covers/" + coverFn);
         }

         return new PodcastDAO().savePodcast(pod)
                 ? "redirect:/author/my-podcasts?status=success"
                 : "redirect:/author/my-podcasts?error=db_fail";

     } catch (Exception e) {
         e.printStackTrace();
         return "redirect:/author/my-podcasts?error=upload_failed";
     }
 }

    @PostMapping("/delete-podcast")
    @ResponseBody
    public String deletePodcast(@RequestParam("id") int id, HttpSession session) {
        if (isNotLoggedIn(session)) return "error";
        return new PodcastDAO().deletePodcast(id) ? "success" : "fail";
    }

    // ── RESOURCE MANAGEMENT ───────────────────────────────────────────
    @GetMapping("/my-resources")
    public String myResources(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
        model.addAttribute("resources", new ResourceDAO().getResourcesByUserId(resolveUserId(session)));
        return "author/author_resources";
    }

    @GetMapping("/resources")
    public String resourcesBrowse(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
     
        ResourceDAO resDao = new ResourceDAO();
        InteractionDAO iDao = new InteractionDAO();
        Integer userId = resolveUserId(session);
     
        List<Resource> resources = resDao.getPublicApprovedResources();
        for (Resource r : resources) {
            r.setLikes(iDao.getLikeCount(r.getId(), "resource"));
            if (userId != 0) {
                r.setLikedByCurrentUser(iDao.isLikedByUser(userId, r.getId(), "resource"));
            }
        }
        model.addAttribute("resources", resources);
        return "author/resources";
    }

    @GetMapping("/upload_resources")
    public String showUploadResource(HttpSession session) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
        return "author/upload_resources";
    }

    @PostMapping("/save-resource")
    public String saveResource(
            @RequestParam(value = "title", required = false) String title,
            @RequestParam(value = "description", required = false) String description,
            @RequestParam(value = "type", required = false, defaultValue = "Link") String type,
            @RequestParam(value = "externalUrl", required = false) String externalUrl,
            @RequestParam(value = "visibility", required = false, defaultValue = "public") String visibility,
            @RequestParam(value = "coverImage", required = false) MultipartFile coverImage,
            @RequestParam(value = "resourceFile", required = false) MultipartFile resourceFile,
            HttpSession session) {

        if (session.getAttribute("userEmail") == null) return "redirect:/auth/login?error=session_expired";
        if (title == null || title.trim().isEmpty()) return "redirect:/author/upload-resource?error=title_missing";
        int userId = resolveUserId(session);
        if (userId == 0) return "redirect:/auth/login?error=no_user_id";

        Resource res = new Resource();
        res.setTitle(title.trim()); res.setDescription(description != null ? description.trim() : "");
        res.setType(type); res.setExternalUrl(externalUrl != null ? externalUrl.trim() : "");
        res.setVisibility(visibility); res.setStatus("pending"); res.setUserId(userId);

        if (coverImage != null && !coverImage.isEmpty()) {
            try {
                String fn = System.currentTimeMillis() + "_" + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
                coverImage.transferTo(new File(getUploadDir(session, "resources/covers") + fn));
                res.setCoverImage("assets/resources/covers/" + fn);
            } catch (Exception e) { e.printStackTrace(); }
        }
        if (resourceFile != null && !resourceFile.isEmpty()) {
            try {
                String fn = System.currentTimeMillis() + "_" + resourceFile.getOriginalFilename().replaceAll("\\s+", "_");
                resourceFile.transferTo(new File(getUploadDir(session, "resources/files") + fn));
                res.setFilePath("assets/resources/files/" + fn);
                if (res.getExternalUrl() == null || res.getExternalUrl().isEmpty())
                    res.setExternalUrl("assets/resources/files/" + fn);
            } catch (Exception e) { e.printStackTrace(); }
        }
        return new ResourceDAO().saveResource(res)
                ? "redirect:/author/my-resources?status=success"
                : "redirect:/author/upload-resource?error=save_failed";
    }

 // ── UPDATE RESOURCE (POST) ───────────────────────────────────────────────
    @PostMapping("/update-resource-full")
    public String updateResourceFull(
            @RequestParam("id")                                                    int           resId,
            @RequestParam("title")                                                 String        title,
            @RequestParam(value = "description",  required = false)                String        description,
            @RequestParam(value = "type",         defaultValue = "PDF")            String        type,
            @RequestParam(value = "externalUrl",  required = false)                String        externalUrl,
            @RequestParam(value = "visibility",   defaultValue = "public")         String        visibility,
            @RequestParam(value = "status",       defaultValue = "pending")        String        status,
            @RequestParam(value = "coverImage",   required = false)                MultipartFile coverImage,
            @RequestParam(value = "resourceFile", required = false)                MultipartFile resourceFile,
            @RequestParam(value = "existingCover",required = false)                String        existingCover,
            @RequestParam(value = "existingFile", required = false)                String        existingFile,
            HttpSession session) {
     
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
        if (title == null || title.trim().isEmpty()) return "redirect:/author/edit-resource?id=" + resId + "&error=title_required";
     
        ResourceDAO dao = new ResourceDAO();
        Resource existing = dao.getResourceById(resId);
        if (existing == null) return "redirect:/author/my-resources?error=not_found";
     
        // Security check
        Integer myId = resolveUserId(session);
        if (existing.getUserId() != myId) return "redirect:/author/my-resources?error=not_yours";
     
        Resource res = new Resource();
        res.setId(resId);
        res.setTitle(title.trim());
        res.setDescription(description != null ? description.trim() : "");
        res.setType(type);
        res.setExternalUrl(externalUrl != null ? externalUrl.trim() : "");
        res.setVisibility(visibility);
        res.setStatus(status);  // draft or pending
        res.setUserId(myId);
     
        // Handle cover image
        if (coverImage != null && !coverImage.isEmpty()) {
            try {
                String fn = System.currentTimeMillis() + "_" + coverImage.getOriginalFilename().replaceAll("\\s+", "_");
                coverImage.transferTo(new java.io.File(getUploadDir(session, "resources/covers") + fn));
                res.setCoverImage("assets/resources/covers/" + fn);
            } catch (Exception e) { res.setCoverImage(existingCover); }
        } else {
            res.setCoverImage(existingCover);
        }
     
        // Handle resource file
        if (resourceFile != null && !resourceFile.isEmpty()) {
            try {
                String fn = System.currentTimeMillis() + "_" + resourceFile.getOriginalFilename().replaceAll("\\s+", "_");
                resourceFile.transferTo(new java.io.File(getUploadDir(session, "resources/files") + fn));
                res.setFilePath("assets/resources/files/" + fn);
                if (res.getExternalUrl() == null || res.getExternalUrl().isEmpty())
                    res.setExternalUrl("assets/resources/files/" + fn);
            } catch (Exception e) { res.setFilePath(existingFile); }
        } else {
            res.setFilePath(existingFile);
        }
     
        boolean updated = dao.updateResourceFull(res);
        return updated
            ? "redirect:/author/my-resources?status=updated"
            : "redirect:/author/edit-resource?id=" + resId + "&error=update_failed";
    }
    
    @GetMapping("/resource/download/{id}")
    public void downloadResource(@PathVariable int id,
                                  HttpSession session,
                                  HttpServletRequest request,
                                  HttpServletResponse response) throws Exception {
        if (isNotLoggedIn(session)) {
            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        ResourceDAO dao = new ResourceDAO();
        Resource res = dao.getResourceById(id);
        if (res == null) {
            response.sendRedirect(request.getContextPath() + "/author/resources");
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

        // Fallback for external URLs
        if (res.getExternalUrl() != null && !res.getExternalUrl().isEmpty()) {
            response.sendRedirect(res.getExternalUrl());
        } else {
            response.sendRedirect(request.getContextPath() + "/author/resources");
        }
    }

    @PostMapping("/delete-resource")
    @ResponseBody
    public String deleteResource(@RequestParam("id") int id, HttpSession session) {
        if (session.getAttribute("userEmail") == null) return "error";
        return new ResourceDAO().deleteResource(id) ? "success" : "fail";
    }
    
 // ── EDIT RESOURCE PAGE (GET) ─────────────────────────────────────────────
    @GetMapping("/edit-resource")
    public String showEditResource(
            @RequestParam("id") int id,
            HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
     
        ResourceDAO dao = new ResourceDAO();
        Resource res = dao.getResourceById(id);
        if (res == null) return "redirect:/author/my-resources?error=not_found";
     
        // Security: author can only edit their own resources
        Integer myId = resolveUserId(session);
        if (res.getUserId() != myId) return "redirect:/author/my-resources?error=not_yours";
     
        model.addAttribute("resource", res);
        return "author/edit_resource";
    }

    // ── PROFILE ───────────────────────────────────────────────────────
    @GetMapping("/profile")
    public String showProfile(HttpSession session, Model model) {
        String email = (String) session.getAttribute("userEmail");
        if (email == null) return "redirect:/auth/login";
        User user = new UserDAO().getUserByEmail(email);
        session.setAttribute("user", user);
        model.addAttribute("user", user);
        return "author/profile";
    }

    @PostMapping("/update-profile")
    @ResponseBody
    public String updateProfile(
            @RequestParam(value = "fullName", required = false) String fullName,
            @RequestParam(value = "bio", required = false) String bio,
            @RequestParam(value = "instagram", required = false) String instagram,
            @RequestParam(value = "website", required = false) String website,
            @RequestParam(value = "profilePhoto", required = false) MultipartFile photo,
            HttpSession session) {
        User current = (User) session.getAttribute("user");
        if (current == null) return "error";
        User updated = new User();
        updated.setId(current.getId());
        updated.setFullName(fullName != null ? fullName : current.getFullName());
        updated.setBio(bio != null ? bio : current.getBio());
        updated.setInstagram(instagram != null ? instagram : current.getInstagram());
        updated.setWebsite(website != null ? website : current.getWebsite());
        if (photo != null && !photo.isEmpty()) {
            try {
                String fn = "profile_" + current.getId() + "_" + System.currentTimeMillis() + ".png";
                photo.transferTo(new File(getUploadDir(session, "profiles") + fn));
                updated.setProfilePhoto("assets/profiles/" + fn);
            } catch (Exception e) { updated.setProfilePhoto(current.getProfilePhoto()); }
        } else { updated.setProfilePhoto(current.getProfilePhoto()); }
        if (new UserDAO().updateProfile(updated)) { session.setAttribute("user", updated); return "success"; }
        return "fail";
    }

    @PostMapping("/change-password")
    @ResponseBody
    public String changePassword(@RequestParam("oldPassword") String oldPass,
                                 @RequestParam("newPassword") String newPass,
                                 HttpSession session) {
        User user = (User) session.getAttribute("user");
        if (user == null) return "error";
        return new UserDAO().verifyAndChangePassword(user.getId(), oldPass, newPass) ? "success" : "fail";
    }

    // ── OTHER PAGES ───────────────────────────────────────────────────
    @GetMapping("/about")
    public String aboutPage(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
        model.addAttribute("about", new AboutDAO().getAboutData());
        return "author/about";
    }

    @GetMapping("/my_inquiries")
    public String myInquiries(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
        model.addAttribute("inquiries",
            new InquiryDAO().getInquiriesByEmail((String) session.getAttribute("userEmail")));
        return "author/my_inquiries";
    }
    
    @GetMapping("/get-blog-content")
    @ResponseBody
    public String getBlogContent(@RequestParam("id") int id, HttpSession session) {
        if (isNotLoggedIn(session)) return "";
        Blog blog = new BlogDAO().getBlogById(id);
        if (blog == null) return "";
        return blog.getContent() != null ? blog.getContent() : "";
    }
    
    @PostMapping("/update-blog")
    public String updateBlog(
            @RequestParam("id")                                                    int           blogId,
            @RequestParam("title")                                                 String        title,
            @RequestParam("content")                                               String        content,
            @RequestParam(value = "category",  required = false, defaultValue = "Technology") String category,
            @RequestParam(value = "thumbnail", required = false)                   MultipartFile thumbnail,
            @RequestParam(value = "existingThumbnail", required = false)           String        existingThumbnail,
            HttpSession session) {
     
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
     
        Blog blog = new Blog();
        blog.setId(blogId);
        blog.setTitle(title);
        blog.setContent(content);
        blog.setCategory(category);
        blog.setStatus("pending");   // re-submit for approval after edit
        blog.setAuthorEmail((String) session.getAttribute("userEmail"));
     
        // Handle thumbnail: new upload → use it; else keep existing
        if (thumbnail != null && !thumbnail.isEmpty()) {
            try {
                String fn = System.currentTimeMillis() + "_"
                            + thumbnail.getOriginalFilename().replaceAll("\\s+", "_");
                thumbnail.transferTo(new java.io.File(getUploadDir(session, "thumbnails") + fn));
                blog.setThumbnail("assets/thumbnails/" + fn);
            } catch (Exception e) {
                e.printStackTrace();
                blog.setThumbnail(existingThumbnail);
            }
        } else if (existingThumbnail != null && !existingThumbnail.isEmpty()) {
            blog.setThumbnail(existingThumbnail);
        } else {
            // No new thumbnail, no existing — keep whatever was in DB
            Blog existing = new BlogDAO().getBlogById(blogId);
            if (existing != null) blog.setThumbnail(existing.getThumbnail());
        }
     
        boolean updated = new BlogDAO().updateBlog(blog);
        return updated
            ? "redirect:/author/my-blogs?status=updated"
            : "redirect:/author/my-blogs?error=update_failed";
    }

 // REPLACE your contact() method with this:
    @GetMapping("/contact")
    public String contact(HttpSession session, Model model) {
        if (isNotLoggedIn(session)) return "redirect:/auth/login";
        model.addAttribute("contact", new ContactInfoDAO().getContactInfo());
        return "author/contact";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        if (session != null) session.invalidate();
        return "redirect:/auth/login?status=logged_out";
    }
}