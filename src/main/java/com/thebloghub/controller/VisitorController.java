package com.thebloghub.controller;

import java.util.List;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;

import com.thebloghub.dao.AboutDAO;
import com.thebloghub.dao.BlogDAO;
import com.thebloghub.dao.InteractionDAO;
import com.thebloghub.dao.PodcastDAO;
import com.thebloghub.dao.ResourceDAO;
import com.thebloghub.model.Blog;
import com.thebloghub.model.Comment;
import com.thebloghub.model.Podcast;
import com.thebloghub.model.Resource;
import com.thebloghub.model.User;
import com.thebloghub.model.About;
//Add import at top:
import com.thebloghub.dao.ContactInfoDAO;
import com.thebloghub.model.ContactInfo;



@Controller
public class VisitorController {

    // ═══════════════════════════════════════
    // HOME
    // ═══════════════════════════════════════
	@GetMapping({ "/", "/home", "/visitor/home", "/visitor/" })
	public String home(Model model) {
	    java.util.List<com.thebloghub.model.Blog> latest = new BlogDAO().getPublishedBlogs();
	    if (latest.size() > 6) latest = latest.subList(0, 6);
	    InteractionDAO iDao = new InteractionDAO();
	    for (com.thebloghub.model.Blog b : latest) {
	        b.setLikes(iDao.getLikeCount(b.getId(), "blog"));
	    }
	    model.addAttribute("blogs", latest);
	    return "visitor/home";
	}

    // ═══════════════════════════════════════
    // BLOGS
    // ═══════════════════════════════════════
	@GetMapping({ "/blogs", "/explore-blogs", "/visitor/blogs" })
	public String blogs(
	        @RequestParam(value = "category", required = false) String category,
	        Model model) {
	    BlogDAO dao = new BlogDAO();
	    java.util.List<com.thebloghub.model.Blog> blogs =
	        (category != null && !category.isEmpty() && !category.equals("All"))
	        ? dao.getPublishedBlogsByCategory(category)
	        : dao.getPublishedBlogs();
	    InteractionDAO iDao = new InteractionDAO();
	    for (com.thebloghub.model.Blog b : blogs) {
	        b.setLikes(iDao.getLikeCount(b.getId(), "blog"));
	    }
	    model.addAttribute("blogs", blogs);
	    model.addAttribute("selectedCategory", category != null ? category : "All");
	    return "visitor/blogs";
	}

    // ═══════════════════════════════════════
    // BLOG DETAIL
    // ═══════════════════════════════════════
	@GetMapping({ "/blog/{id}", "/visitor/blog/{id}" })
	public String blogDetails(@PathVariable("id") int id,
	                          HttpSession session, Model model) {
	    BlogDAO blogDao     = new BlogDAO();
	    InteractionDAO iDao = new InteractionDAO();
	 
	    Blog blog = blogDao.getPublishedBlogById(id);
	    if (blog == null) return "redirect:/blogs";
	 
	    blogDao.incrementView(id);
	 
	    Integer userId = getLoggedInUserId(session);
	    int uid = userId != null ? userId : 0;
	 
	    int likeCount   = iDao.getLikeCount(id, "blog");
	    boolean isLiked = uid > 0 && iDao.isLikedByUser(uid, id, "blog");
	 
	    // ── FIX: pass userId (0 for visitors — no liked state needed) ──
	    java.util.List<com.thebloghub.model.Comment> comments =
	        iDao.getComments(id, "blog", uid);
	 
	    java.util.List<Blog> related = blogDao.getRelatedBlogs(id, blog.getCategory());
	 
	    model.addAttribute("blog",         blog);
	    model.addAttribute("likeCount",    likeCount);
	    model.addAttribute("isLiked",      isLiked);
	    model.addAttribute("comments",     comments);
	    model.addAttribute("commentCount", comments.size());
	    model.addAttribute("related",      related);
	    return "visitor/blog_details";   // used for unlogged visitors
	}

    // ═══════════════════════════════════════
    // PODCASTS
    // ═══════════════════════════════════════
    @GetMapping({ "/podcasts", "/visitor/podcasts" })
    public String podcasts(Model model) {
        model.addAttribute("podcasts", new PodcastDAO().getApprovedPodcasts());
        return "visitor/podcasts";
    }

    // ═══════════════════════════════════════
    // RESOURCES LISTING
    // ═══════════════════════════════════════
    @GetMapping({ "/resources", "/visitor/resources" })
    public String resources(Model model) {
        model.addAttribute("resources", new ResourceDAO().getPublicApprovedResources());
        return "visitor/resources";
    }

    // ═══════════════════════════════════════
    // RESOURCE DETAIL PAGE  →  /resource/{id}
    // Shows full resource info + comments
    // ═══════════════════════════════════════
    @GetMapping({ "/resource/{id}", "/visitor/resource/{id}" })
    public String resourceDetail(@PathVariable("id") int id,
                                 HttpSession session, Model model) {
        ResourceDAO    resDao = new ResourceDAO();
        InteractionDAO iDao   = new InteractionDAO();

        Resource res = resDao.getResourceById(id);
        if (res == null) return "redirect:/resources";

        // Like state for logged-in users
        int     likeCount = iDao.getLikeCount(id, "resource");
        boolean isLiked   = false;
        Integer userId    = getLoggedInUserId(session);
        if (userId != null) isLiked = iDao.isLikedByUser(userId, id, "resource");

        // Comments
        List<Comment> comments = iDao.getComments(id, "resource");

        // Related resources (same type, excluding current)
        List<Resource> related = resDao.getRelatedResources(id, res.getType());

        model.addAttribute("resource",      res);
        model.addAttribute("likeCount",     likeCount);
        model.addAttribute("isLiked",       isLiked);
        model.addAttribute("comments",      comments);
        model.addAttribute("commentCount",  comments.size());
        model.addAttribute("related",       related);
        return "visitor/resource_detail";
    }

    // ═══════════════════════════════════════
    // DOWNLOAD HANDLER  →  /resource/download/{id}
    // Logged-in: increments count + redirects to file
    // Visitor:   redirects to login
    // ═══════════════════════════════════════
    @GetMapping({ "/resource/download/{id}", "/visitor/resource/download/{id}" })
    public String downloadResource(@PathVariable("id") int id, HttpSession session) {
        // Must be logged in to download
        if (session.getAttribute("userEmail") == null) {
            return "redirect:/auth/login?error=login_required&next=/resource/" + id;
        }
        ResourceDAO dao = new ResourceDAO();
        Resource res    = dao.getResourceById(id);
        if (res == null) return "redirect:/resources";

        // Increment download counter
        dao.incrementDownloads(id);

        // Redirect to the actual file or external URL
        if (res.getFilePath() != null && !res.getFilePath().isEmpty()) {
            return "redirect:/" + res.getFilePath();
        }
        if (res.getExternalUrl() != null && !res.getExternalUrl().isEmpty()) {
            return "redirect:" + res.getExternalUrl();
        }
        return "redirect:/resources";
    }
    
 // ✅ FIXED
    @GetMapping({ "/about", "/visitor/about" })
    public String about(Model model) {
        model.addAttribute("about", new AboutDAO().getAboutData());
        return "visitor/about";
    }

    // Replace existing contact() method:
    @GetMapping({ "/contact", "/visitor/contact" })
    public String contact(Model model) {
        model.addAttribute("contact", new ContactInfoDAO().getContactInfo());
        return "visitor/contact";
    }
    // ═══════════════════════════════════════
    // STATIC PAGES
    // ═══════════════════════════════════════
    
    @GetMapping({ "/categories", "/visitor/categories" }) public String categories() { return "visitor/categories"; }
    @GetMapping({ "/news",       "/visitor/news"       }) public String news()       { return "visitor/news"; }

    @PostMapping({ "/contact", "/visitor/contact" })
    public String handleContact(@RequestParam String name, @RequestParam String message) {
        return "redirect:/contact?status=sent";
    }

    // ─── Helper ──────────────────────────────────────
    private Integer getLoggedInUserId(HttpSession session) {
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) {
            User user = (User) session.getAttribute("user");
            if (user != null) userId = user.getId();
        }
        return userId;
    }
}