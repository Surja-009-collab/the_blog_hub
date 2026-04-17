package com.thebloghub.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.thebloghub.model.Comment;
import com.thebloghub.util.DBConnection;

public class InteractionDAO {

    // ═══════════════════════════════════════════════
    // 1️⃣  CONTENT LIKES
    // ═══════════════════════════════════════════════

    public boolean toggleLike(int userId, int contentId, String contentType) {
        if (isLikedByUser(userId, contentId, contentType)) {
            String sql = "DELETE FROM likes WHERE user_id=? AND content_id=? AND content_type=?";
            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId); ps.setInt(2, contentId); ps.setString(3, contentType);
                ps.executeUpdate();
            } catch (Exception e) { e.printStackTrace(); }
            return false;
        } else {
            String sql = "INSERT INTO likes (user_id, content_id, content_type) VALUES (?,?,?)";
            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId); ps.setInt(2, contentId); ps.setString(3, contentType);
                ps.executeUpdate();
            } catch (Exception e) { e.printStackTrace(); }
            return true;
        }
    }

    public boolean isLikedByUser(int userId, int contentId, String contentType) {
        String sql = "SELECT id FROM likes WHERE user_id=? AND content_id=? AND content_type=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId); ps.setInt(2, contentId); ps.setString(3, contentType);
            return ps.executeQuery().next();
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public int getLikeCount(int contentId, String contentType) {
        String sql = "SELECT COUNT(*) FROM likes WHERE content_id=? AND content_type=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, contentId); ps.setString(2, contentType);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    // ═══════════════════════════════════════════════
    // 2️⃣  COMMENTS
    //
    // HOW MULTIPLE REPLIES ARE STORED IN DB:
    // ────────────────────────────────────────────────
    // All replies to a comment share the same parent_id (the
    // top-level comment's id). Reply-to-reply also gets the
    // top-level comment's id as parent_id so everything stays
    // in one flat list under the original comment.
    //
    // Example:
    //   Comment A  (id=10, parent_id=0)
    //   Reply B    (id=11, parent_id=10)
    //   Reply C    (id=12, parent_id=10)  ← reply to B, same parent
    //   Reply D    (id=13, parent_id=10)  ← another reply
    //
    // This is intentional — unlimited nesting in SQL is complex
    // and unnecessary for a blog. All replies show as a flat
    // indented list under the original comment.
    // ═══════════════════════════════════════════════

    public boolean saveComment(int userId, int contentId, String contentType,
                               String commentText, int parentId) {
        String sql = "INSERT INTO comments (user_id, content_id, content_type, comment, parent_id) " +
                     "VALUES (?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, contentId);
            ps.setString(3, contentType);
            ps.setString(4, commentText);
            ps.setInt(5, parentId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean saveComment(int userId, int contentId, String contentType, String commentText) {
        return saveComment(userId, contentId, contentType, commentText, 0);
    }

    /**
     * Returns top-level comments with replies nested.
     * Also marks which comments the current user has LIKED so the
     * ❤️ heart stays red on page refresh without an extra round-trip.
     *
     * @param currentUserId  0 if not logged in — no likes marked
     */
    public List<Comment> getComments(int contentId, String contentType, int currentUserId) {
        List<Comment> all = new ArrayList<>();

        String sql = "SELECT c.id, c.parent_id, c.comment, c.created_at, c.likes, " +
                     "u.full_name, u.profile_photo " +
                     "FROM comments c " +
                     "JOIN users u ON c.user_id = u.id " +
                     "WHERE c.content_id=? AND c.content_type=? " +
                     "ORDER BY c.created_at ASC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, contentId);
            ps.setString(2, contentType);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Comment c = new Comment();
                c.setId(rs.getInt("id"));
                c.setParentId(rs.getInt("parent_id"));
                c.setComment(rs.getString("comment"));
                c.setCreatedAt(rs.getTimestamp("created_at"));
                c.setLikes(rs.getInt("likes"));
                c.setUserName(rs.getString("full_name"));
                String photo = rs.getString("profile_photo");
                c.setUserPhoto(photo != null && !photo.trim().isEmpty() ? photo : null);
                // ── FIX: mark liked state so heart is red on refresh ──
                if (currentUserId > 0) {
                    c.setLikedByCurrentUser(isCommentLikedByUser(currentUserId, c.getId()));
                }
                all.add(c);
            }
        } catch (Exception e) { e.printStackTrace(); }

        // Build tree: top-level comments + nest replies under them
        List<Comment> roots = new ArrayList<>();
        for (Comment c : all) {
            if (c.getParentId() == 0) {
                roots.add(c);
            } else {
                for (Comment parent : all) {
                    if (parent.getId() == c.getParentId()) {
                        parent.getReplies().add(c);
                        break;
                    }
                }
            }
        }
        return roots;
    }

    /** Overload used when userId is unknown (no liked-state needed). */
    public List<Comment> getComments(int contentId, String contentType) {
        return getComments(contentId, contentType, 0);
    }

    public int getCommentCount(int contentId, String contentType) {
        String sql = "SELECT COUNT(*) FROM comments WHERE content_id=? AND content_type=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, contentId); ps.setString(2, contentType);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    // ═══════════════════════════════════════════════
    // 3️⃣  COMMENT LIKES
    // ═══════════════════════════════════════════════

    public boolean toggleCommentLike(int userId, int commentId) {
        boolean alreadyLiked = isCommentLikedByUser(userId, commentId);
        try (Connection con = DBConnection.getConnection()) {
            if (alreadyLiked) {
                PreparedStatement del = con.prepareStatement(
                    "DELETE FROM comment_likes WHERE user_id=? AND comment_id=?");
                del.setInt(1, userId); del.setInt(2, commentId); del.executeUpdate();
                PreparedStatement dec = con.prepareStatement(
                    "UPDATE comments SET likes = GREATEST(0, likes - 1) WHERE id=?");
                dec.setInt(1, commentId); dec.executeUpdate();
                return false;
            } else {
                PreparedStatement ins = con.prepareStatement(
                    "INSERT IGNORE INTO comment_likes (user_id, comment_id) VALUES (?,?)");
                ins.setInt(1, userId); ins.setInt(2, commentId); ins.executeUpdate();
                PreparedStatement inc = con.prepareStatement(
                    "UPDATE comments SET likes = likes + 1 WHERE id=?");
                inc.setInt(1, commentId); inc.executeUpdate();
                return true;
            }
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean isCommentLikedByUser(int userId, int commentId) {
        String sql = "SELECT 1 FROM comment_likes WHERE user_id=? AND comment_id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId); ps.setInt(2, commentId);
            return ps.executeQuery().next();
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public int getCommentLikeCount(int commentId) {
        String sql = "SELECT likes FROM comments WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, commentId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    // ═══════════════════════════════════════════════
    // 4️⃣  SHARES
    // ═══════════════════════════════════════════════

    public boolean logShare(int userId, int contentId, String contentType, String platform) {
        String sql = "INSERT INTO shares (user_id, content_id, content_type, platform) VALUES (?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId); ps.setInt(2, contentId);
            ps.setString(3, contentType); ps.setString(4, platform);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public int getShareCount(int contentId, String contentType) {
        String sql = "SELECT COUNT(*) FROM shares WHERE content_id=? AND content_type=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, contentId); ps.setString(2, contentType);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }
}