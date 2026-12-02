declare module '$env/dynamic/private' {
	export const env: {
		BREVO_API_KEY?: string;
		MAIL_FROM?: string;
		SUPABASE_SERVICE_ROLE_KEY?: string;
		[key: string]: string | undefined;
	};
}
