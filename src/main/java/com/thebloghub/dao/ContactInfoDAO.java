package com.thebloghub.dao;

import java.sql.*;
import com.thebloghub.model.ContactInfo;
import com.thebloghub.util.DBConnection;

public class ContactInfoDAO {

    public ContactInfo getContactInfo() {
        ContactInfo c = new ContactInfo();
        String sql = "SELECT * FROM contact_info LIMIT 1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                c.setHeroTitle(rs.getString("hero_title"));
                c.setHeroSubtitle(rs.getString("hero_subtitle"));
                c.setAddress(rs.getString("address"));
                c.setEmail(rs.getString("email"));
                c.setPhone(rs.getString("phone"));
                c.setWorkingHours(rs.getString("working_hours"));
                c.setFaq1Question(rs.getString("faq1_question"));
                c.setFaq1Answer(rs.getString("faq1_answer"));
                c.setFaq2Question(rs.getString("faq2_question"));
                c.setFaq2Answer(rs.getString("faq2_answer"));
                c.setFaq3Question(rs.getString("faq3_question"));
                c.setFaq3Answer(rs.getString("faq3_answer"));
                c.setFaq4Question(rs.getString("faq4_question"));
                c.setFaq4Answer(rs.getString("faq4_answer"));
            } else {
                setDefaults(c);
            }
        } catch (Exception e) {
            System.err.println("ContactInfoDAO.getContactInfo() ERROR: " + e.getMessage());
            setDefaults(c);
        }
        return c;
    }

    public boolean updateContactInfo(ContactInfo c) {
        String sql = "UPDATE contact_info SET " +
            "hero_title=?, hero_subtitle=?, address=?, email=?, phone=?, working_hours=?, " +
            "faq1_question=?, faq1_answer=?, faq2_question=?, faq2_answer=?, " +
            "faq3_question=?, faq3_answer=?, faq4_question=?, faq4_answer=? " +
            "WHERE id=1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1,  c.getHeroTitle());
            ps.setString(2,  c.getHeroSubtitle());
            ps.setString(3,  c.getAddress());
            ps.setString(4,  c.getEmail());
            ps.setString(5,  c.getPhone());
            ps.setString(6,  c.getWorkingHours());
            ps.setString(7,  c.getFaq1Question());
            ps.setString(8,  c.getFaq1Answer());
            ps.setString(9,  c.getFaq2Question());
            ps.setString(10, c.getFaq2Answer());
            ps.setString(11, c.getFaq3Question());
            ps.setString(12, c.getFaq3Answer());
            ps.setString(13, c.getFaq4Question());
            ps.setString(14, c.getFaq4Answer());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("ContactInfoDAO.updateContactInfo() ERROR: " + e.getMessage());
            return false;
        }
    }

    private void setDefaults(ContactInfo c) {
        c.setHeroTitle("Get in Touch");
        c.setHeroSubtitle("Have questions, feedback, or ideas? We'd love to hear from you.");
        c.setAddress("Rajkot, India");
        c.setEmail("support@thebloghub.com");
        c.setPhone("+91 98765 43210");
        c.setWorkingHours("Mon - Fri : 9AM - 6PM");
        c.setFaq1Question("What is The Blog Hub?");
        c.setFaq1Answer("A modern content platform for articles, podcasts, and resources.");
        c.setFaq2Question("How can I publish my own blog?");
        c.setFaq2Answer("Register as an author and submit posts through your dashboard.");
        c.setFaq3Question("Are articles free to read?");
        c.setFaq3Answer("Yes, all published articles are freely accessible.");
        c.setFaq4Question("How often is new content published?");
        c.setFaq4Answer("We publish fresh content regularly.");
    }
}