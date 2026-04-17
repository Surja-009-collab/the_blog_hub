package com.thebloghub.dao;

import java.sql.*;
import java.util.*;

import com.thebloghub.model.Inquiry;
import com.thebloghub.util.DBConnection;

public class InquiryDAO {

    // 🔹 SAVE
    public boolean saveInquiry(Inquiry inquiry) {
        boolean status = false;
        try {
            Connection con = DBConnection.getConnection();
            String sql = "INSERT INTO inquiries(name,email,subject,message) VALUES (?,?,?,?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, inquiry.getName());
            ps.setString(2, inquiry.getEmail());
            ps.setString(3, inquiry.getSubject());
            ps.setString(4, inquiry.getMessage());
            int result = ps.executeUpdate();
            if(result > 0){
                status = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return status;
    }

    // 🔹 FETCH ALL
    public List<Inquiry> getAllInquiries() {
        List<Inquiry> list = new ArrayList<>();
        try {
            Connection con = DBConnection.getConnection();
            String sql = "SELECT * FROM inquiries ORDER BY created_at DESC";
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Inquiry i = new Inquiry();
                i.setId(rs.getInt("id"));
                i.setName(rs.getString("name"));
                i.setEmail(rs.getString("email"));
                i.setSubject(rs.getString("subject"));
                i.setMessage(rs.getString("message"));
                i.setStatus(rs.getString("status"));
                i.setCreatedAt(rs.getString("created_at"));
                i.setReply(rs.getString("reply"));
                list.add(i);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    
 // 🔹 SAVE ADMIN REPLY (FIXED)
    public boolean saveReply(int id, String reply) {
        boolean status = false;
        try (Connection con = DBConnection.getConnection()) {
            String sql = "UPDATE inquiries SET reply=?, status='Replied' WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, reply);
            ps.setInt(2, id);
            System.out.println("ID: " + id);       // 🔥 DEBUG
            System.out.println("Reply: " + reply); // 🔥 DEBUG
            int result = ps.executeUpdate();
            if(result > 0){
                status = true;
                System.out.println("✅ Reply Saved in DB");
            } else {
                System.out.println("❌ No row updated (check ID)");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return status;
    }
    
 // 🔹 FETCH BY USER EMAIL (FOR AUTHOR SIDE)
    public List<Inquiry> getInquiriesByEmail(String email) {
        List<Inquiry> list = new ArrayList<>();

        try {
            Connection con = DBConnection.getConnection();
            String sql = "SELECT * FROM inquiries WHERE email=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Inquiry i = new Inquiry();
                i.setSubject(rs.getString("subject"));
                i.setMessage(rs.getString("message"));
                i.setStatus(rs.getString("status"));
                i.setReply(rs.getString("reply"));
                list.add(i);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    
 // ── ADD this method to your existing InquiryDAO.java ─────────────────────────

    /**
     * Counts inquiries with status = 'New' (not yet replied).
     * Used by Admin Dashboard to show new inquiry badge.
     */
    public int countNewInquiries() {
        String sql = "SELECT COUNT(*) FROM inquiries WHERE status = 'New'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }
    
 // Add this method to InquiryDAO.java
    public Inquiry getInquiryById(int id) {
        String sql = "SELECT * FROM inquiries WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Inquiry i = new Inquiry();
                i.setId(rs.getInt("id"));
                i.setName(rs.getString("name"));
                i.setEmail(rs.getString("email"));
                i.setSubject(rs.getString("subject"));
                i.setMessage(rs.getString("message"));
                i.setStatus(rs.getString("status"));
                i.setReply(rs.getString("reply"));
                return i;
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }


// ── ADD this method to your existing ResourceDAO.java ────────────────────────

    /**
     * Counts resources by a given status (e.g. "pending", "approved", "rejected").
     * Used by Admin Dashboard pending-approval badge.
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
    
 // ── ADD THIS METHOD to your existing InquiryDAO.java ─────────────────
 // Place it alongside your other methods (getAllInquiries, saveReply, etc.)

 /**
  * Delete an inquiry by ID.
  * Called by POST /admin/delete-inquiry
  */
 public boolean deleteInquiry(int id) {
     String sql = "DELETE FROM inquiries WHERE id = ?";
     try (Connection con = DBConnection.getConnection();
          PreparedStatement ps = con.prepareStatement(sql)) {
         ps.setInt(1, id);
         return ps.executeUpdate() > 0;
     } catch (Exception e) {
         e.printStackTrace();
         return false;
     }
 }
}