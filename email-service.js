class EmailService {
    constructor() {
        this.serviceID = 'service_gmail';         // Replace with your EmailJS Service ID
        this.templateID = 'template_verification';// Replace with your EmailJS Template ID
        this.userID = 'your_emailjs_user_id';     // Replace with your EmailJS Public Key
        this.emailJSLoaded = false;

        // Load EmailJS library asynchronously
        this.loadEmailJS();
    }

    loadEmailJS() {
        return new Promise((resolve, reject) => {
            if (window.emailjs) {
                emailjs.init(this.userID);
                this.emailJSLoaded = true;
                resolve(true);
            } else {
                const script = document.createElement('script');
                script.src = 'https://cdn.jsdelivr.net/npm/@emailjs/browser@3/dist/email.min.js';
                script.onload = () => {
                    emailjs.init(this.userID);
                    this.emailJSLoaded = true;
                    console.log('EmailJS initialized');
                    resolve(true);
                };
                script.onerror = (err) => {
                    console.error('Failed to load EmailJS script', err);
                    this.emailJSLoaded = false;
                    reject(err);
                };
                document.head.appendChild(script);
            }
        });
    }

    async sendVerificationEmail(email, fullName, verificationCode) {
        try {
            // Wait for EmailJS to load
            if (!this.emailJSLoaded) {
                await this.loadEmailJS();
            }

            const response = await emailjs.send(this.serviceID, this.templateID, {
                to_email: email,
                to_name: fullName,
                verification_code: verificationCode,
                from_name: 'Course Management System'
            });

            console.log('EmailJS sent successfully:', response);
            return { success: true, message: 'Verification email sent' };

        } catch (error) {
            console.warn('EmailJS sending failed, using mailto fallback', error);
            this.sendEmailViaMailto(email, verificationCode);
            return { success: false, message: 'EmailJS failed, fallback to mailto' };
        }
    }

    sendEmailViaMailto(email, verificationCode) {
        const subject = encodeURIComponent('Email Verification - Course Management System');
        const body = encodeURIComponent(
            `Your verification code is: ${verificationCode}\n\n` +
            `Please enter this code to verify your email address.\n\n` +
            `This code will expire in 15 minutes.`
        );
        const mailtoLink = `mailto:${email}?subject=${subject}&body=${body}`;
        window.open(mailtoLink, '_blank');
        console.log('Opened mailto link as fallback');
    }
}

// Make it globally accessible
window.EmailService = EmailService;
