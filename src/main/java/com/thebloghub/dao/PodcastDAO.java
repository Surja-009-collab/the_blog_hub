package com.thebloghub.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.thebloghub.model.Podcast;
import com.thebloghub.util.DBConnection;

public class PodcastDAO {

    // ══════════════════════════════════════════════════════
    // 🌍 VISITOR: Only approved podcasts
    // ══════════════════════════════════════════════════════

    public List<Podcast> getApprovedPodcasts() {
        List<Podcast> list = new ArrayList<>();
        String sql = "SELECT p.*, u.full_name AS author_name, u.profile_photo AS author_profile_photo " +
                     "FROM podcasts p " +
                     "LEFT JOIN users u ON p.user_id = u.id " +
                     "WHERE p.status = 'approved' " +
                     "ORDER BY p.created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Podcast p = mapPodcast(rs);
                try { p.setAuthorName(rs.getString("author_name")); } catch (Exception ignored) {}
                try { p.setAuthorProfilePhoto(rs.getString("author_profile_photo")); } catch (Exception ignored) {}
                list.add(p);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // ══════════════════════════════════════════════════════
    // 👤 AUTHOR: Save new podcast (status = 'pending')
    // ══════════════════════════════════════════════════════

    public boolean savePodcast(Podcast pod) {
        String sql = "INSERT INTO podcasts " +
                     "(title, description, file_path, media_type, cover_image, category, user_id, status, created_at) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, pod.getTitle());
            ps.setString(2, pod.getDescription());
            ps.setString(3, pod.getFilePath());
            ps.setString(4, pod.getMediaType() != null ? pod.getMediaType() : "audio");
            ps.setString(5, pod.getCoverImage());
            ps.setString(6, pod.getCategory());
            ps.setInt(7,    pod.getUserId());
            ps.setString(8, pod.getStatus() != null ? pod.getStatus() : "pending");
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean deletePodcast(int id) {
        String sql = "DELETE FROM podcasts WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public List<Podcast> getPodcastsByUserId(Integer userId) {
        List<Podcast> list = new ArrayList<>();
        String sql = "SELECT * FROM podcasts WHERE user_id = ? ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapPodcast(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public Podcast getPodcastById(int id) {
        String sql = "SELECT p.*, u.full_name AS author_name, u.profile_photo AS author_profile_photo FROM podcasts p " +
                     "LEFT JOIN users u ON p.user_id = u.id WHERE p.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Podcast p = mapPodcast(rs);
                try { p.setAuthorName(rs.getString("author_name")); } catch (Exception ignored) {}
                try { p.setAuthorProfilePhoto(rs.getString("author_profile_photo")); } catch (Exception ignored) {}
                return p;
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    public boolean updatePodcast(Podcast pod) {
        String sql = "UPDATE podcasts " +
                     "SET title=?, description=?, category=?, status=?, " +
                     "cover_image=?, file_path=?, media_type=? " +
                     "WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, pod.getTitle());
            ps.setString(2, pod.getDescription());
            ps.setString(3, pod.getCategory());
            ps.setString(4, pod.getStatus());
            ps.setString(5, pod.getCoverImage());
            ps.setString(6, pod.getFilePath());
            ps.setString(7, pod.getMediaType() != null ? pod.getMediaType() : "audio");
            ps.setInt(8, pod.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // ══════════════════════════════════════════════════════
    // 🔑 ADMIN: See all podcasts, update status
    // ══════════════════════════════════════════════════════

    public List<Podcast> getAllPodcasts() {
        List<Podcast> list = new ArrayList<>();
        String sql = "SELECT p.*, u.full_name AS author_name, u.profile_photo AS author_profile_photo " +
                     "FROM podcasts p " +
                     "LEFT JOIN users u ON p.user_id = u.id " +
                     "ORDER BY p.created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Podcast p = mapPodcast(rs);
                try { p.setAuthorName(rs.getString("author_name")); } catch (Exception ignored) {}
                try { p.setAuthorProfilePhoto(rs.getString("author_profile_photo")); } catch (Exception ignored) {}
                list.add(p);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    /** Admin approves / rejects */
    public boolean updateStatus(int id, String status) {
        String sql = "UPDATE podcasts SET status = ? WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // ─── Helper ───────────────────────────────────────────────────────
    private Podcast mapPodcast(ResultSet rs) throws SQLException {
        Podcast p = new Podcast();
        p.setId(rs.getInt("id"));
        p.setTitle(rs.getString("title"));
        p.setDescription(rs.getString("description"));
        p.setFilePath(rs.getString("file_path"));
        p.setStatus(rs.getString("status"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUserId(rs.getInt("user_id"));
        try { p.setViews(rs.getInt("views")); }              catch (Exception ignored) {}
        try { p.setCoverImage(rs.getString("cover_image")); } catch (Exception ignored) {}
        try { p.setCategory(rs.getString("category")); }     catch (Exception ignored) {}
        // media_type: safe fallback to "audio" if column missing or null
        try {
            String mt = rs.getString("media_type");
            p.setMediaType(mt != null && !mt.isEmpty() ? mt : "audio");
        } catch (Exception ignored) { p.setMediaType("audio"); }
        return p;
    }
}