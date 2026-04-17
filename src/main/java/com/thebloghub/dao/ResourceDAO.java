package com.thebloghub.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.thebloghub.model.Resource;
import com.thebloghub.util.DBConnection;

public class ResourceDAO {

    // ══════════════════════════════════════════════════════════════
    // 🌍 VISITOR / PUBLIC — only approved + public
    // ══════════════════════════════════════════════════════════════

    public List<Resource> getPublicApprovedResources() {
        List<Resource> list = new ArrayList<>();
        String sql = "SELECT r.*, u.full_name AS author_name, u.profile_photo AS author_photo " +
                "FROM resources r " +
                "LEFT JOIN users u ON r.user_id = u.id " +
                "WHERE r.visibility = 'public' AND r.status = 'approved' " +
                "ORDER BY r.created_at DESC";
    
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapResource(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // ══════════════════════════════════════════════════════════════
    // 👤 AUTHOR — own resources (all statuses)
    // ══════════════════════════════════════════════════════════════

    public List<Resource> getResourcesByUserId(int userId) {
        List<Resource> list = new ArrayList<>();
        String sql = "SELECT * FROM resources WHERE user_id = ? ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapResource(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    /**
     * Save a new resource.
     * Saves: title, description, type, external_url,
     *        cover_image, file_path, visibility, status, user_id
     */
    public boolean saveResource(Resource res) {
        String sql = "INSERT INTO resources " +
                     "(title, description, type, external_url, visibility, status, user_id, " +
                     "cover_image, file_path, created_at) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP)";
     
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
     
            ps.setString(1, res.getTitle()       != null ? res.getTitle().trim()       : "Untitled");
            ps.setString(2, res.getDescription() != null ? res.getDescription().trim() : "");
            ps.setString(3, res.getType()        != null ? res.getType()               : "Link");
            ps.setString(4, res.getExternalUrl() != null ? res.getExternalUrl().trim() : "");
            ps.setString(5, res.getVisibility()  != null ? res.getVisibility()         : "public");
            ps.setString(6, res.getStatus()      != null ? res.getStatus()             : "pending");
            ps.setInt(7,    res.getUserId());
            ps.setString(8, res.getCoverImage()  != null ? res.getCoverImage()         : ""); // cover_image
            ps.setString(9, res.getFilePath()    != null ? res.getFilePath()           : ""); // file_path
     
            return ps.executeUpdate() > 0;
     
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateResource(Resource res) {
        String sql = "UPDATE resources " +
                     "SET title=?, description=?, type=?, external_url=?, " +
                     "    cover_image=?, file_path=?, visibility=? " +
                     "WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, res.getTitle());
            ps.setString(2, res.getDescription());
            ps.setString(3, res.getType());
            ps.setString(4, res.getExternalUrl());
            ps.setString(5, res.getCoverImage());
            ps.setString(6, res.getFilePath());
            ps.setString(7, res.getVisibility());
            ps.setInt(8, res.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean deleteResource(int id) {
        String sql = "DELETE FROM resources WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // ══════════════════════════════════════════════════════════════
    // 🔑 ADMIN — all resources
    // ══════════════════════════════════════════════════════════════

    public List<Resource> getAllResources() {
        List<Resource> list = new ArrayList<>();
        String sql = "SELECT r.*, u.full_name AS author_name " +
                     "FROM resources r " +
                     "LEFT JOIN users u ON r.user_id = u.id " +
                     "ORDER BY r.created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapResource(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public boolean updateStatus(int id, String status) {
        String sql = "UPDATE resources SET status=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    /** Increment download count */
    public boolean incrementDownloads(int id) {
        String sql = "UPDATE resources SET downloads = downloads + 1 WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // ── 🔧 Central mapper ─────────────────────────────────────────
    private Resource mapResource(ResultSet rs) throws SQLException {
        Resource res = new Resource();
        res.setId(rs.getInt("id"));
        res.setTitle(rs.getString("title"));
        res.setDescription(rs.getString("description"));
        res.setType(rs.getString("type"));
        res.setExternalUrl(rs.getString("external_url"));
        res.setVisibility(rs.getString("visibility"));
        res.setStatus(rs.getString("status"));
        res.setUserId(rs.getInt("user_id"));
        res.setCreatedAt(rs.getTimestamp("created_at"));
        // Optional columns — use try/catch so missing columns don't crash
        try { res.setCoverImage(rs.getString("cover_image")); } catch (Exception ignored) {}
        try { res.setFilePath(rs.getString("file_path")); }     catch (Exception ignored) {}
        try { res.setDownloads(rs.getInt("downloads")); }       catch (Exception ignored) {}
        try { res.setAuthorName(rs.getString("author_name")); } catch (Exception ignored) {}
        try { res.setAuthorPhoto(rs.getString("author_photo")); } catch (Exception ignored) {}
        return res;
    }
    
 // ================================================================
//  ADD these 3 methods to ResourceDAO.java
//  VisitorController calls all three but they were missing
// ================================================================

// ── 1. getResourceById(int id) ────────────────────────────────
public Resource getResourceById(int id) {
    String sql = "SELECT r.*, u.full_name AS author_name " +
                 "FROM resources r " +
                 "LEFT JOIN users u ON r.user_id = u.id " +
                 "WHERE r.id = ?";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setInt(1, id);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) return mapResource(rs);
    } catch (Exception e) { e.printStackTrace(); }
    return null;
}

// ── 2. getRelatedResources(int currentId, String type) ────────
public List<Resource> getRelatedResources(int currentId, String type) {
    List<Resource> list = new ArrayList<>();
    String sql = "SELECT r.*, u.full_name AS author_name " +
                 "FROM resources r " +
                 "LEFT JOIN users u ON r.user_id = u.id " +
                 "WHERE r.status = 'approved' AND r.visibility = 'public' " +
                 "AND r.type = ? AND r.id != ? " +
                 "ORDER BY r.created_at DESC LIMIT 3";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, type);
        ps.setInt(2, currentId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) list.add(mapResource(rs));
    } catch (Exception e) { e.printStackTrace(); }
    return list;
}
/**
 * Counts blogs by a given status (e.g. "pending", "published", "rejected").
 * Used by the Admin Dashboard to show pending-approval badge.
 */
public int countByStatus(String status) {
    String sql = "SELECT COUNT(*) FROM resources WHERE status = ?";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, status);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) return rs.getInt(1);
    } catch (Exception e) { e.printStackTrace(); }
    return 0;
}

/**
 * Full resource update — used by author edit page and admin edit.
 * Updates all fields including status (draft, pending, approved).
 */
public boolean updateResourceFull(Resource res) {
    String sql = "UPDATE resources SET title=?, description=?, type=?, external_url=?, " +
                 "cover_image=?, file_path=?, visibility=?, status=? WHERE id=?";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, res.getTitle());
        ps.setString(2, res.getDescription());
        ps.setString(3, res.getType());
        ps.setString(4, res.getExternalUrl() != null ? res.getExternalUrl() : "");
        ps.setString(5, res.getCoverImage()  != null ? res.getCoverImage()  : "");
        ps.setString(6, res.getFilePath()    != null ? res.getFilePath()    : "");
        ps.setString(7, res.getVisibility()  != null ? res.getVisibility()  : "public");
        ps.setString(8, res.getStatus()      != null ? res.getStatus()      : "pending");
        ps.setInt(9, res.getId());
        return ps.executeUpdate() > 0;
    } catch (Exception e) { e.printStackTrace(); return false; }
}
 

/**
 * Counts pending blogs for a specific author.
 * Used by the Author Dashboard pending badge.
 * (This may already exist in your file — if so, skip adding it again.)
 */
public int getPendingCountByAuthor(String email) {
    String sql = "SELECT COUNT(*) FROM resources WHERE author_email = ? AND status = 'pending'";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, email);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) return rs.getInt(1);
    } catch (Exception e) { e.printStackTrace(); }
    return 0;
}
}