package com.smartqueue.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * Intercepts every request.
 * If no session/user exists, redirects to /login.
 * Public resources (CSS, JS, login page) are whitelisted.
 */
@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpReq = (HttpServletRequest) request;
        HttpServletResponse httpResp = (HttpServletResponse) response;

        String uri = httpReq.getRequestURI();
        String ctx = httpReq.getContextPath();

        // Whitelist: login, static assets
        boolean isPublic = uri.equals(ctx + "/login")
                || uri.startsWith(ctx + "/css/")
                || uri.startsWith(ctx + "/js/")
                || uri.startsWith(ctx + "/images/");

        if (isPublic) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = httpReq.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            httpResp.sendRedirect(ctx + "/login");
            return;
        }

        chain.doFilter(request, response);
    }
}
