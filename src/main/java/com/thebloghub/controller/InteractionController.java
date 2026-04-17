package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;
import com.thebloghub.dao.InteractionDAO;
import com.thebloghub.dao.UserDAO;
import com.thebloghub.model.User;
import com.thebloghub.model.Comment;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.List;

@Controller
@RequestMapping("/interact")
public class InteractionController {

    private final InteractionDAO dao     = new InteractionDAO();
    private final UserDAO        userDao = new UserDAO();

    // ─── Resolve userId from session — tries all possible attribute names
    private Integer getLoggedInUserId(HttpSession session) {
        if (session == null) return null;

        Object raw = session.getAttribute("userId");
        if (raw instanceof Integer) return (Integer) raw;
        if (raw instanceof String) {
            try { return Integer.parseInt((String) raw); } catch (NumberFormatException ignored) {}
        }

        Object userObj = session.getAttribute("user");
        if (userObj instanceof User) {
            int id = ((User) userObj).getId();
            if (id > 0) return id;
        }

        Object emailObj = session.getAttribute("userEmail");
        if (emailObj instanceof String) {
            String email = (String) emailObj;
            if (!email.trim().isEmpty()) {
                User u = userDao.getUserByEmail(email);
                if (u != null && u.getId() > 0) {
                    session.setAttribute("userId", u.getId());
                    return u.getId();
                }
            }
        }

        Object email2 = session.getAttribute("email");
        if (email2 instanceof String) {
            String email = (String) email2;
            if (!email.trim().isEmpty()) {
                User u = userDao.getUserByEmail(email);
                if (u != null && u.getId() > 0) {
                    session.setAttribute("userId", u.getId());
                    return u.getId();
                }
            }
        }
        return null;
    }

    // ═══════════════════════════════════════════════════════
    // 1️⃣  LIKE TOGGLE  →  POST /interact/like
    // ═══════════════════════════════════════════════════════
    @PostMapping("/like")
    @ResponseBody
    public String toggleLike(
            @RequestParam("contentId")   int contentId,
            @RequestParam("contentType") String contentType,
            HttpSession session) {

        Integer userId = getLoggedInUserId(session);
        if (userId == null) return "login_required";

        boolean nowLiked = dao.toggleLike(userId, contentId, contentType);
        int newCount     = dao.getLikeCount(contentId, contentType);
        return (nowLiked ? "liked" : "unliked") + ":" + newCount;
    }

    // ═══════════════════════════════════════════════════════
    // 2️⃣  POST COMMENT  →  POST /interact/comment
    // ═══════════════════════════════════════════════════════
    @PostMapping("/comment")
    @ResponseBody
    public String postComment(
            @RequestParam("contentId")   int    contentId,
            @RequestParam("contentType") String contentType,
            @RequestParam("comment")     String commentText,
            @RequestParam(value = "parentId", required = false, defaultValue = "0") int parentId,
            HttpSession session) {

        Integer userId = getLoggedInUserId(session);
        System.out.println("[comment] userId=" + userId + " text=" + commentText);

        if (userId == null) return "login_required";
        if (commentText == null || commentText.trim().isEmpty()) return "error";

        boolean saved = dao.saveComment(userId, contentId, contentType, commentText.trim(), parentId);
        return saved ? "success" : "fail";
    }

    // ═══════════════════════════════════════════════════════
    // 3️⃣  GET COMMENTS  →  GET /interact/comment
    //    FIX: pass userId so likedByCurrentUser is populated
    //         in the JSON — heart stays red on refresh.
    // ═══════════════════════════════════════════════════════
    @GetMapping("/comment")
    @ResponseBody
    public String getComments(
            @RequestParam("contentId")   int    contentId,
            @RequestParam("contentType") String contentType,
            HttpSession session) {

        try {
            // Resolve userId — 0 if not logged in (no liked-state needed)
            Integer userId = getLoggedInUserId(session);
            int uid = (userId != null) ? userId : 0;

            List<Comment> comments = dao.getComments(contentId, contentType, uid);
            ObjectMapper mapper = new ObjectMapper();
            return mapper.writeValueAsString(comments);
        } catch (Exception e) {
            e.printStackTrace();
            return "[]";
        }
    }

    // ═══════════════════════════════════════════════════════
    // 4️⃣  LIKE A COMMENT  →  POST /interact/comment-like
    // ═══════════════════════════════════════════════════════
    @PostMapping("/comment-like")
    @ResponseBody
    public String toggleCommentLike(
            @RequestParam("commentId") int commentId,
            HttpSession session) {

        Integer userId = getLoggedInUserId(session);
        if (userId == null) return "login_required";

        boolean nowLiked = dao.toggleCommentLike(userId, commentId);
        int newCount     = dao.getCommentLikeCount(commentId);
        return (nowLiked ? "liked" : "unliked") + ":" + newCount;
    }

    // ═══════════════════════════════════════════════════════
    // 5️⃣  LOG SHARE  →  POST /interact/share
    // ═══════════════════════════════════════════════════════
    @PostMapping("/share")
    @ResponseBody
    public String logShare(
            @RequestParam("contentId")   int contentId,
            @RequestParam("contentType") String contentType,
            @RequestParam(value = "platform", defaultValue = "link") String platform,
            HttpSession session) {

        Integer userId = getLoggedInUserId(session);
        if (userId == null) return "login_required";

        boolean saved = dao.logShare(userId, contentId, contentType, platform);
        return saved ? "success" : "fail";
    }

    // ═══════════════════════════════════════════════════════
    // 6️⃣  INCREMENT VIEW  →  POST /interact/increment-view
    //    Called from JSP when a podcast/blog is opened
    // ═══════════════════════════════════════════════════════
    @PostMapping("/increment-view")
    @ResponseBody
    public String incrementView(
            @RequestParam("contentId")   int    contentId,
            @RequestParam("contentType") String contentType) {
        // Update views column in the appropriate table
        try (java.sql.Connection con = com.thebloghub.util.DBConnection.getConnection()) {
            String table = "podcast".equalsIgnoreCase(contentType) ? "podcasts"
                         : "blog".equalsIgnoreCase(contentType)    ? "blogs"
                         : "resources";
            String sql = "UPDATE " + table + " SET views = views + 1 WHERE id = ?";
            java.sql.PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, contentId);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
        return "ok";
    }
}