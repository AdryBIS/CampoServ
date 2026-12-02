import { defineEnvVars } from '@sveltejs/kit/env';

export const variables = defineEnvVars({
	SUPABASE_URL: {
		public: true,
		description: 'URL pública del proyecto Supabase'
	},
	SUPABASE_ANON_KEY: {
		public: true,
		description: 'Anon key pública de Supabase'
	},
	BREVO_API_KEY: {
		public: false,
		schema: (value) => value ?? '',
		description: 'API key de Brevo para enviar reportes (solo servidor)'
	},
	MAIL_FROM: {
		public: false,
		schema: (value) => value ?? 'CampoServ <noreply@camposerv.local>',
		description: 'Remitente del correo de reportes'
	}
});
