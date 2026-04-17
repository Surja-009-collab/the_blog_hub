// ══════════════════════════════════════════════════════════════
// BlogDAO.java — supports video_file, video_url, gallery_images
//
// DB MIGRATION (run once):
//   ALTER TABLE blogs ADD COLUMN video_file    VARCHAR(500) NULL;
//   ALTER TABLE blogs ADD COLUMN video_url     VARCHAR(500) NULL;
//   ALTER TABLE blogs ADD COLUMN gallery_images TEXT        NULL;
// ══════════════════════════════════════════════════════════════

package com.thebloghub.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.thebloghub.model.Blog;
import com.thebloghub.util.DBConnection;

public class BlogDAO {

    // ══════════════════════════════════════════════════════
    // 🌍 VISITOR / VIEWER  (published only)
    // ══════════════════════════════════════════════════════

    public List<Blog> getPublishedBlogs() {
        List<Blog> list = new ArrayList<>();
        String sql = "SELECT b.*, u.full_name AS author_name, u.bio AS author_bio, u.profile_photo " +
                     "FROM blogs b LEFT JOIN users u ON b.author_email = u.email " +
                     "WHERE b.status = 'published' ORDER BY b.created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapFull(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public List<Blog> getPublishedBlogsByCategory(String category) {
        List<Blog> list = new ArrayList<>();
        String sql = "SELECT b.*, u.full_name AS author_name, u.bio AS author_bio, u.profile_photo " +
                     "FROM blogs b LEFT JOIN users u ON b.author_email = u.email " +
                     "WHERE b.status = 'published' AND b.category = ? ORDER BY b.created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, category);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapFull(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public Blog getPublishedBlogById(int id) {
        String sql = "SELECT b.*, u.full_name AS author_name, u.bio AS author_bio, u.profile_photo " +
                     "FROM blogs b LEFT JOIN users u ON b.author_email = u.email " +
                     "WHERE b.id = ? AND b.status = 'published'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) { Blog b = mapFull(rs); b.setAuthorBio(rs.getString("author_bio")); return b; }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    public void incrementView(int blogId) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("UPDATE blogs SET views = views + 1 WHERE id = ?")) {
            ps.setInt(1, blogId); ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    public List<Blog> getRelatedBlogs(int currentId, String category) {
        List<Blog> list = new ArrayList<>();
        String sql = "SELECT b.*, u.full_name AS author_name, u.profile_photo " +
                     "FROM blogs b LEFT JOIN users u ON b.author_email = u.email " +
                     "WHERE b.status = 'published' AND b.category = ? AND b.id != ? " +
                     "ORDER BY b.created_at DESC LIMIT 3";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, category); ps.setInt(2, currentId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapFull(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // ══════════════════════════════════════════════════════
    // 👤 AUTHOR
    // ══════════════════════════════════════════════════════

    public List<Blog> getBlogsByAuthor(String email) {
        List<Blog> list = new ArrayList<>();
        String sql = "SELECT * FROM blogs WHERE author_email=? ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapBasic(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public boolean saveBlog(Blog blog) {
        String sql = "INSERT INTO blogs (title, category, content, status, author_email, " +
                     "thumbnail, video_file, video_url, gallery_images, views, likes, created_at) " +
                     "VALUES (?,?,?,?,?,?,?,?,?,0,0,CURRENT_TIMESTAMP)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, blog.getTitle());
            ps.setString(2, blog.getCategory());
            ps.setString(3, blog.getContent());
            ps.setString(4, blog.getStatus());
            ps.setString(5, blog.getAuthorEmail());
            ps.setString(6, blog.getThumbnail());
            ps.setString(7, blog.getVideoFile());
            ps.setString(8, blog.getVideoUrl());
            ps.setString(9, blog.getGalleryImages());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean updateBlog(Blog blog) {
        String sql;
        if (blog.getThumbnail() != null) {
            sql = "UPDATE blogs SET title=?,category=?,content=?,status=?,thumbnail=?," +
                  "video_file=?,video_url=?,gallery_images=? WHERE id=?";
        } else {
            sql = "UPDATE blogs SET title=?,category=?,content=?,status=?," +
                  "video_file=?,video_url=?,gallery_images=? WHERE id=?";
        }
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, blog.getTitle());
            ps.setString(2, blog.getCategory());
            ps.setString(3, blog.getContent());
            ps.setString(4, blog.getStatus());
            int idx = 5;
            if (blog.getThumbnail() != null) ps.setString(idx++, blog.getThumbnail());
            ps.setString(idx++, blog.getVideoFile());
            ps.setString(idx++, blog.getVideoUrl());
            ps.setString(idx++, blog.getGalleryImages());
            ps.setInt(idx,   blog.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean deleteBlog(int id) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("DELETE FROM blogs WHERE id=?")) {
            ps.setInt(1, id); return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public Blog getBlogById(int id) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT * FROM blogs WHERE id=?")) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapBasic(rs);
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    public int getPendingCountByAuthor(String email) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "SELECT COUNT(*) FROM blogs WHERE author_email=? AND status='pending'")) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    // ── ADMIN ─────────────────────────────────────────────────────

    public List<Blog> getAllBlogs() {
        List<Blog> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT * FROM blogs ORDER BY created_at DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapBasic(rs));
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public boolean updateBlogStatus(int blogId, String status) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("UPDATE blogs SET status=? WHERE id=?")) {
            ps.setString(1, status); ps.setInt(2, blogId); return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public int countByStatus(String status) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM blogs WHERE status = ?")) {
            ps.setString(1, status);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    // ── MAPPERS ───────────────────────────────────────────────────

    private Blog mapFull(ResultSet rs) throws SQLException {
        Blog blog = mapBasic(rs);
        try { blog.setAuthorName(rs.getString("author_name")); }  catch (Exception ignored) {}
        try { blog.setAuthorBio(rs.getString("author_bio")); }    catch (Exception ignored) {}
        try {
            String photo = rs.getString("profile_photo");
            if (photo != null && !photo.isBlank()) blog.setAuthorPhoto(photo);
        } catch (Exception ignored) {}
        return blog;
    }

    private Blog mapBasic(ResultSet rs) throws SQLException {
        Blog blog = new Blog();
        blog.setId(rs.getInt("id"));
        blog.setTitle(rs.getString("title"));
        blog.setCategory(rs.getString("category"));
        blog.setContent(rs.getString("content"));
        blog.setStatus(rs.getString("status"));
        blog.setViews(rs.getInt("views"));
        blog.setLikes(rs.getInt("likes"));
        blog.setCreatedAt(rs.getTimestamp("created_at"));
        blog.setAuthorEmail(rs.getString("author_email"));
        try { blog.setThumbnail(rs.getString("thumbnail")); }        catch (Exception ignored) {}
        try { blog.setVideoFile(rs.getString("video_file")); }       catch (Exception ignored) {}
        try { blog.setVideoUrl(rs.getString("video_url")); }         catch (Exception ignored) {}
        try { blog.setGalleryImages(rs.getString("gallery_images")); } catch (Exception ignored) {}
        return blog;
    }
}