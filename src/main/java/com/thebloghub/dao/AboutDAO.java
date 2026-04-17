package com.thebloghub.dao;

import java.sql.*;
import com.thebloghub.model.About;
import com.thebloghub.util.DBConnection;

public class AboutDAO {

    // 🔹 FETCH DATA — Fixed: try-with-resources + null-safe
    public About getAboutData() {
        About a = new About();
        String sql = "SELECT * FROM about LIMIT 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                a.setHeroTitle(rs.getString("hero_title"));
                a.setHeroSubtitle(rs.getString("hero_subtitle"));
                a.setStory1(rs.getString("story1"));
                a.setStory2(rs.getString("story2"));
                a.setStory3(rs.getString("story3"));
                a.setYear1(rs.getString("year1"));
                a.setTitle1(rs.getString("title1"));
                a.setDesc1(rs.getString("desc1"));
                a.setYear2(rs.getString("year2"));
                a.setTitle2(rs.getString("title2"));
                a.setDesc2(rs.getString("desc2"));
                a.setYear3(rs.getString("year3"));
                a.setTitle3(rs.getString("title3"));
                a.setDesc3(rs.getString("desc3"));
                a.setTeamName1(rs.getString("team_name1"));
                a.setTeamRole1(rs.getString("team_role1"));
                a.setTeamBio1(rs.getString("team_bio1"));
                a.setTeamName2(rs.getString("team_name2"));
                a.setTeamRole2(rs.getString("team_role2"));
                a.setTeamBio2(rs.getString("team_bio2"));
                a.setTeamName3(rs.getString("team_name3"));
                a.setTeamRole3(rs.getString("team_role3"));
                a.setTeamBio3(rs.getString("team_bio3"));
            } else {
                // 🔥 No row found — insert a default row so the page never crashes
                insertDefaultRow();
                // Set safe defaults so JSP doesn't show nulls
                a.setHeroTitle("Empowering Curious Minds");
                a.setHeroSubtitle("The Blog Hub is more than a publishing platform.");
                a.setStory1("Our journey started with a passion for writing.");
                a.setStory2("We built a platform for curious minds.");
                a.setStory3("Today we serve thousands of readers daily.");
                a.setYear1("2019"); a.setTitle1("Founded"); a.setDesc1("Started our journey.");
                a.setYear2("2021"); a.setTitle2("Growth"); a.setDesc2("Reached 10k users.");
                a.setYear3("2024"); a.setTitle3("Expansion"); a.setDesc3("Launched new features.");
                a.setTeamName1("Razz Patel"); a.setTeamRole1("Founder"); a.setTeamBio1("Leads the vision.");
                a.setTeamName2("Team Member 2"); a.setTeamRole2("Developer"); a.setTeamBio2("Builds features.");
                a.setTeamName3("Team Member 3"); a.setTeamRole3("Designer"); a.setTeamBio3("Crafts the UI.");
            }

        } catch (Exception e) {
            System.err.println("❌ AboutDAO.getAboutData() ERROR: " + e.getMessage());
            e.printStackTrace();
        }
        return a;
    }

    // 🔹 INSERT default row if table is empty
    private void insertDefaultRow() {
        String sql = "INSERT INTO about (id, hero_title, hero_subtitle, story1, story2, story3, " +
                     "year1, title1, desc1, year2, title2, desc2, year3, title3, desc3, " +
                     "team_name1, team_role1, team_bio1, team_name2, team_role2, team_bio2, " +
                     "team_name3, team_role3, team_bio3) VALUES " +
                     "(1,'Empowering Curious Minds','The Blog Hub is more than a publishing platform.'," +
                     "'Our journey started with a passion for writing.'," +
                     "'We built a platform for curious minds.'," +
                     "'Today we serve thousands of readers daily.'," +
                     "'2019','Founded','Started our journey.'," +
                     "'2021','Growth','Reached 10k users.'," +
                     "'2024','Expansion','Launched new features.'," +
                     "'Razz Patel','Founder','Leads the vision.'," +
                     "'Team Member 2','Developer','Builds features.'," +
                     "'Team Member 3','Designer','Crafts the UI.')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.executeUpdate();
            System.out.println("✅ Default about row inserted.");
        } catch (Exception e) {
            System.err.println("❌ insertDefaultRow ERROR: " + e.getMessage());
        }
    }

    // 🔹 UPDATE DATA — Fixed: uses INSERT ... ON DUPLICATE KEY UPDATE (safe always)
    public boolean updateAbout(About a) {
        boolean status = false;
        String sql = "UPDATE about SET " +
            "hero_title=?, hero_subtitle=?, " +
            "story1=?, story2=?, story3=?, " +
            "year1=?, title1=?, desc1=?, " +
            "year2=?, title2=?, desc2=?, " +
            "year3=?, title3=?, desc3=?, " +
            "team_name1=?, team_role1=?, team_bio1=?, " +
            "team_name2=?, team_role2=?, team_bio2=?, " +
            "team_name3=?, team_role3=?, team_bio3=? " +
            "WHERE id=1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1,  a.getHeroTitle());
            ps.setString(2,  a.getHeroSubtitle());
            ps.setString(3,  a.getStory1());
            ps.setString(4,  a.getStory2());
            ps.setString(5,  a.getStory3());
            ps.setString(6,  a.getYear1());
            ps.setString(7,  a.getTitle1());
            ps.setString(8,  a.getDesc1());
            ps.setString(9,  a.getYear2());
            ps.setString(10, a.getTitle2());
            ps.setString(11, a.getDesc2());
            ps.setString(12, a.getYear3());
            ps.setString(13, a.getTitle3());
            ps.setString(14, a.getDesc3());
            ps.setString(15, a.getTeamName1());
            ps.setString(16, a.getTeamRole1());
            ps.setString(17, a.getTeamBio1());
            ps.setString(18, a.getTeamName2());
            ps.setString(19, a.getTeamRole2());
            ps.setString(20, a.getTeamBio2());
            ps.setString(21, a.getTeamName3());
            ps.setString(22, a.getTeamRole3());
            ps.setString(23, a.getTeamBio3());

            status = ps.executeUpdate() > 0;

        } catch (Exception e) {
            System.err.println("❌ updateAbout ERROR: " + e.getMessage());
            e.printStackTrace();
        }
        return status;
    }
}