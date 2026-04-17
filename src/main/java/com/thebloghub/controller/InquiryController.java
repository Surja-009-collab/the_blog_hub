package com.thebloghub.controller;

import java.util.List;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import com.thebloghub.dao.InquiryDAO;
import com.thebloghub.model.Inquiry;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

@Controller
@RequestMapping("/inquiry")
public class InquiryController {

	@PostMapping("/send")
	public String sendInquiry(HttpServletRequest request, HttpSession session) {
	    String name    = request.getParameter("name");
	    String subject = request.getParameter("subject");
	    String message = request.getParameter("message");
	    String email   = (String) session.getAttribute("userEmail");
	    if (email == null) email = request.getParameter("email");

	    Inquiry inquiry = new Inquiry();
	    inquiry.setName(name);
	    inquiry.setEmail(email);
	    inquiry.setSubject(subject);
	    inquiry.setMessage(message);

	    new InquiryDAO().saveInquiry(inquiry);

	    // redirect back to the correct contact page based on role
	    String role = (String) session.getAttribute("userRole");
	    if ("viewer".equalsIgnoreCase(role)) {
	        return "redirect:/viewer/contact?success=true";
	    }
	    return "redirect:/author/contact?success=true";
	}
    
    @PostMapping("/reply")
    public String replyInquiry(
            @RequestParam("id") int id,
            @RequestParam("reply") String reply) {

        InquiryDAO dao = new InquiryDAO();

        dao.saveReply(id, reply);

        return "redirect:/admin/inquiries";
    }
    
 // 🔹 AUTHOR INQUIRIES PAGE
    @GetMapping("/author/my_inquiries")
    public String authorInquiries(HttpSession session, HttpServletRequest request) {

        String email = (String) session.getAttribute("userEmail");

        InquiryDAO dao = new InquiryDAO();
        List<Inquiry> list = dao.getInquiriesByEmail(email);

        request.setAttribute("inquiries", list);

        return "author/inquiries"; // JSP
    }
}