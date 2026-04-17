package com.thebloghub.dao;
 
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;
import com.thebloghub.model.User;
import com.thebloghub.util.DBConnection;
 
public class UserDAO {
 
    // ── Login validation ──────────────────────────────────────────────
    public User validateUser(String email, String password) {
        String sql = "SELECT * FROM users WHERE email=? AND password=? AND is_verified=TRUE";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapUser(rs);
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }
 
    // ── Register ──────────────────────────────────────────────────────
    public boolean registerUser(User user, String token) {
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement check = con.prepareStatement("SELECT id FROM users WHERE email=?");
            check.setString(1, user.getEmail());
            if (check.executeQuery().next()) return false;
 
            String sql = "INSERT INTO users (full_name, email, password, role, gender, dob, phone, token, is_verified) " +
                         "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getRole());
            ps.setString(5, user.getGender());
            if (user.getDob() != null && !user.getDob().isEmpty()) {
                ps.setDate(6, java.sql.Date.valueOf(user.getDob()));
            } else {
                ps.setNull(6, Types.DATE);
            }
            ps.setString(7, user.getPhone());
            ps.setString(8, token);
            ps.setBoolean(9, false);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
 
    // ── Verify email ──────────────────────────────────────────────────
    public boolean verifyUser(String token) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "UPDATE users SET is_verified=TRUE WHERE token=?")) {
            ps.setString(1, token);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
 
    
    // ── Get user by email ─────────────────────────────────────────────
    public User getUserByEmail(String email) {
        String sql = "SELECT * FROM users WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapUser(rs);
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }
 
 // ═══════════════════════════════════════════════════════════════════
//  REGISTRATION OTP METHODS — add these inside UserDAO class
// ═══════════════════════════════════════════════════════════════════

/**
 * Registers a new user with a 6-digit OTP (unverified).
 * Replaces the old registerUser(user, token) method for the OTP flow.
 */
public boolean registerUserWithOtp(User user, String otp) {
    try (Connection con = DBConnection.getConnection()) {

        // Check duplicate email
        PreparedStatement check = con.prepareStatement("SELECT id FROM users WHERE email=?");
        check.setString(1, user.getEmail());
        if (check.executeQuery().next()) return false;  // already registered

        String sql = "INSERT INTO users " +
                     "(full_name, email, password, role, gender, dob, phone, " +
                     " reg_otp, reg_otp_at, is_verified) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), 0)";

        PreparedStatement ps = con.prepareStatement(sql);
        ps.setString(1, user.getFullName());
        ps.setString(2, user.getEmail());
        ps.setString(3, user.getPassword());
        ps.setString(4, user.getRole());
        ps.setString(5, user.getGender());
        if (user.getDob() != null && !user.getDob().isEmpty()) {
            ps.setDate(6, java.sql.Date.valueOf(user.getDob()));
        } else {
            ps.setNull(6, java.sql.Types.DATE);
        }
        ps.setString(7, user.getPhone());
        ps.setString(8, otp);
        return ps.executeUpdate() > 0;

    } catch (Exception e) { e.printStackTrace(); return false; }
}

/**
 * Verifies registration OTP.
 *
 * @return  1  — OTP correct and within 2-minute window
 *          -1 — OTP expired (older than 2 minutes)
 *          0  — OTP wrong / user not found
 */
public int verifyRegistrationOtp(String email, String enteredOtp) {
    String sql = "SELECT reg_otp, reg_otp_at FROM users WHERE email=? AND is_verified=0";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setString(1, email);
        ResultSet rs = ps.executeQuery();

        if (!rs.next()) return 0; // no unverified user with that email

        String storedOtp = rs.getString("reg_otp");
        Timestamp otpAt  = rs.getTimestamp("reg_otp_at");

        if (storedOtp == null || !storedOtp.equals(enteredOtp)) return 0; // wrong OTP

        // Check 2-minute expiry
        long ageMs = System.currentTimeMillis() - otpAt.getTime();
        if (ageMs > 2 * 60 * 1000) return -1; // expired

        return 1; // ✅ valid

    } catch (Exception e) { e.printStackTrace(); return 0; }
}

/**
 * Marks the user as verified and clears the registration OTP.
 */
public boolean activateUser(String email) {
    String sql = "UPDATE users SET is_verified=1, reg_otp=NULL, reg_otp_at=NULL WHERE email=?";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, email);
        return ps.executeUpdate() > 0;
    } catch (Exception e) { e.printStackTrace(); return false; }
}

    // ── Update profile ────────────────────────────────────────────────
    public boolean updateProfile(User user) {
        String sql = "UPDATE users SET full_name=?, bio=?, instagram=?, website=?, profile_photo=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getBio());
            ps.setString(3, user.getInstagram());
            ps.setString(4, user.getWebsite());
            ps.setString(5, user.getProfilePhoto());
            ps.setInt(6, user.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
 
    // ── Admin update (by email) ───────────────────────────────────────
    public boolean updateUser(User user) {
        String sql = "UPDATE users SET full_name=?, bio=?, instagram=?, website=? WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getBio());
            ps.setString(3, user.getInstagram());
            ps.setString(4, user.getWebsite());
            ps.setString(5, user.getEmail());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
 
    // ── Change password ───────────────────────────────────────────────
    public boolean verifyAndChangePassword(int userId, String oldPass, String newPass) {
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement check = con.prepareStatement(
                    "SELECT id FROM users WHERE id=? AND password=?");
            check.setInt(1, userId);
            check.setString(2, oldPass);
            if (!check.executeQuery().next()) return false;
            PreparedStatement update = con.prepareStatement(
                    "UPDATE users SET password=? WHERE id=?");
            update.setString(1, newPass);
            update.setInt(2, userId);
            return update.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
 
    // ── Get all users (admin) ─────────────────────────────────────────
    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "SELECT * FROM users ORDER BY id DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setFullName(rs.getString("full_name"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role"));
                list.add(u);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // ═══════════════════════════════════════════════════════════════════
    //  OTP METHODS — Forgot Password Flow (all original, unchanged)
    // ═══════════════════════════════════════════════════════════════════

    public boolean saveOtp(String email, String otp) {
        String sql = "UPDATE users SET otp_code=?, otp_created_at=NOW(), otp_used=0, " +
                     "otp_attempts = otp_attempts + 1 WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, otp);
            ps.setString(2, email);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean verifyOtp(String email, String otp) {
        String sql = "SELECT otp_code FROM users " +
                     "WHERE email=? AND otp_used=0 " +
                     "AND otp_created_at >= DATE_SUB(NOW(), INTERVAL 10 MINUTE)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String stored = rs.getString("otp_code");
                return otp != null && otp.equals(stored);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    public boolean isOtpExpired(String email) {
        String sql = "SELECT otp_created_at, otp_used FROM users WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                if (rs.getInt("otp_used") == 1) return true;
                Timestamp created = rs.getTimestamp("otp_created_at");
                if (created == null) return true;
                long ageMs = System.currentTimeMillis() - created.getTime();
                return ageMs > 10 * 60 * 1000L;
            }
        } catch (Exception e) { e.printStackTrace(); }
        return true;
    }

    public boolean markOtpUsed(String email) {
        String sql = "UPDATE users SET otp_used=1 WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public int getOtpAttemptCount(String email) {
        String sql = "SELECT otp_attempts, otp_blocked_until FROM users WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Timestamp blocked = rs.getTimestamp("otp_blocked_until");
                if (blocked != null && blocked.getTime() < System.currentTimeMillis()) {
                    resetOtpAttempts(email);
                    return 0;
                }
                return rs.getInt("otp_attempts");
            }
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    private void resetOtpAttempts(String email) {
        String sql = "UPDATE users SET otp_attempts=0, otp_blocked_until=NULL WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    public boolean isOtpBlocked(String email) {
        String sql = "SELECT otp_blocked_until FROM users WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Timestamp blocked = rs.getTimestamp("otp_blocked_until");
                if (blocked == null) return false;
                return blocked.getTime() > System.currentTimeMillis();
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    public boolean blockOtpForUser(String email) {
        String sql = "UPDATE users SET otp_blocked_until = DATE_ADD(NOW(), INTERVAL 24 HOUR) WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean resetPassword(String email, String newPassword) {
        String sql = "UPDATE users SET password=?, otp_code=NULL, otp_used=1, " +
                     "otp_attempts=0, otp_blocked_until=NULL WHERE email=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, newPassword);
            ps.setString(2, email);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    // ═══════════════════════════════════════════════════════════════════
    //  NEW METHODS — Admin Manage Users CRUD
    // ═══════════════════════════════════════════════════════════════════

    /**
     * Get all users with computed content count (blogs + podcasts + resources).
     * Used by admin/manage-users page.
     */
    public List<User> getAllUsersWithContentCount() {
        List<User> list = new ArrayList<>();
        String sql =
            "SELECT u.id, u.full_name, u.email, u.role, u.is_active, u.created_at, " +
            "  (SELECT COUNT(*) FROM blogs b WHERE b.author_email = u.email) + " +
            "  (SELECT COUNT(*) FROM podcasts p WHERE p.user_id = u.id) + " +
            "  (SELECT COUNT(*) FROM resources r WHERE r.user_id = u.id) AS content_count " +
            "FROM users u ORDER BY u.created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setFullName(rs.getString("full_name"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role"));
                u.setIsActive(rs.getInt("is_active"));
                u.setContentCount(rs.getInt("content_count"));
                Timestamp ts = rs.getTimestamp("created_at");
                if (ts != null) {
                    u.setCreatedAt(ts);
                    u.setCreatedAtFormatted(new SimpleDateFormat("yyyy-MM-dd").format(ts));
                }
                list.add(u);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    /**
     * Add a new user from admin panel (pre-verified, active by default).
     */
    public boolean addUser(User u) {
        String sql = "INSERT INTO users (full_name, email, password, role, is_verified, is_active) " +
                     "VALUES (?, ?, ?, ?, 1, 1)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, u.getFullName());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getPassword());
            ps.setString(4, u.getRole());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    /**
     * Update name, email, role only (no password change).
     */
    public boolean adminUpdateUser(User u) {
        String sql = "UPDATE users SET full_name=?, email=?, role=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, u.getFullName());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getRole());
            ps.setInt(4, u.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    /**
     * Update name, email, role AND password.
     */
    public boolean adminUpdateUserWithPassword(User u) {
        String sql = "UPDATE users SET full_name=?, email=?, role=?, password=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, u.getFullName());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getRole());
            ps.setString(4, u.getPassword());
            ps.setInt(5, u.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    /**
     * Delete a user by ID.
     */
    public boolean deleteUser(int id) {
        String sql = "DELETE FROM users WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    /**
     * Set is_active = 1 (activate) or 0 (suspend).
     */
    public boolean setUserActiveStatus(int id, int isActive) {
        String sql = "UPDATE users SET is_active=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, isActive);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

 // ── 🔧 Central mapper ─────────────────────────────────────────────
    private User mapUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setFullName(rs.getString("full_name"));
        user.setEmail(rs.getString("email"));
        user.setRole(rs.getString("role"));
        user.setBio(rs.getString("bio"));
        user.setInstagram(rs.getString("instagram"));
        user.setWebsite(rs.getString("website"));
 
        // 🔥 FIX: only profile_photo column exists — profile_pic column was dropped
        try {
            String photo = rs.getString("profile_photo");
            user.setProfilePhoto(photo != null && !photo.isBlank() ? photo : null);
        } catch (Exception ignored) {}
 
        // Optional columns — don't crash if missing
        try { user.setCreatedAt(rs.getTimestamp("created_at")); } catch (Exception ignored) {}
        try { user.setIsActive(rs.getInt("is_active")); }        catch (Exception ignored) {}
 
        return user;
    }
}