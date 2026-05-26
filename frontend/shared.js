// API Configuration
const CONFIG = {
    BACKEND_URL: 'http://localhost:8080',  // Java Spring Boot backend
    NODE_URL: 'http://localhost:5000'      // Node.js service (for contacts, reviews)
};

document.addEventListener('DOMContentLoaded', () => {
    injectHeader();
    injectFooter();
    setupAuth();
});

function injectHeader() {
    const header = document.createElement('header');
    header.id = 'global-header';
    
    const currentUser = localStorage.getItem("currentUser") || "Guest";
    
    header.innerHTML = `
        <a href="maininterface.html" class="logo">
            <i class="fa-solid fa-hospital-user"></i>
            <span>GraphiCare</span>
        </a>
        <nav class="nav-links">
            <a href="maininterface.html">Dashboard</a>
            <a href="MedicalServices.html">Services</a>
            <a href="HealthCheckupPackages.html">Packages</a>
            <a href="healthproblems.html">Health Problems</a>
            <a href="laboratory.html">Laboratory</a>
            <a href="ourdoctor.html">Doctors</a>
            <a href="patienttestimonials.html">Reviews</a>
            <a href="contactus.html">Contact</a>
            <a href="emergency.html" style="color: var(--danger-color);"><i class="fa-solid fa-truck-medical"></i> Emergency</a>
        </nav>
        <div class="user-auth">
            <div class="user-profile">
                <i class="fa-solid fa-circle-user"></i>
                <span>${currentUser}</span>
            </div>
            <a href="#" id="global-logout" style="margin-left: 15px; font-size: 0.85rem; color: #888; text-decoration: none;">Logout</a>
        </div>
    `;
    
    document.body.prepend(header);
    
    document.getElementById('global-logout')?.addEventListener('click', (e) => {
        e.preventDefault();
        localStorage.removeItem("currentUser");
        window.location.href = "index.html";
    });
}

function injectFooter() {
    const footer = document.createElement('footer');
    footer.id = 'global-footer';
    
    footer.innerHTML = `
        <div class="footer-grid">
            <div class="footer-section">
                <h3>GraphiCare</h3>
                <p>Providing world-class healthcare with a human touch. Your wellness is our mission.</p>
            </div>
            <div class="footer-section">
                <h3>Quick Links</h3>
                <a href="maininterface.html">Home Dashboard</a>
                <a href="MedicalServices.html">Medical Services</a>
                <a href="HealthCheckupPackages.html">Health Packages</a>
                <a href="checkappointment.html">My Appointments</a>
            </div>
            <div class="footer-section">
                <h3>Contact</h3>
                <p><i class="fa-solid fa-location-dot"></i> 123 Health St, Wellness City</p>
                <p><i class="fa-solid fa-phone"></i> +91 98765 43210</p>
                <p><i class="fa-solid fa-envelope"></i> help@graphicare.com</p>
            </div>
        </div>
        <div class="footer-bottom">
            &copy; 2026 GraphiCare Hospital Management System. All rights reserved.
        </div>
    `;
    
    document.body.appendChild(footer);
}

function setupAuth() {
    const currentUser = localStorage.getItem("currentUser");
    const publicPages = ['index.html', 'signup.html', 'contactus.html', 'emergency.html'];
    const pathParts = window.location.pathname.split('/');
    const currentPage = pathParts[pathParts.length - 1] || "index.html";
    
    if (!currentUser && !publicPages.includes(currentPage)) {
        console.log("Blocking access to: " + currentPage);
        window.location.href = "index.html";
    }
}

/**
 * Utility: Get Query Parameters
 */
function getQueryParam(param) {
    const urlParams = new URLSearchParams(window.location.search);
    return urlParams.get(param);
}
