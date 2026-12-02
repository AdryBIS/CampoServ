import { fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	if (locals.session && locals.perfil?.rol === 'coordinador') {
		redirect(303, '/tablero');
	}
	return {
		aviso: url.searchParams.get('aviso')
	};
};

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const form = await request.formData();
		const email = String(form.get('email') ?? '').trim();
		const password = String(form.get('password') ?? '');

		if (!email || !password) {
			return fail(400, { error: 'Captura correo y contraseña.', email });
		}

		const { data: authData, error } = await locals.supabase.auth.signInWithPassword({
			email,
			password
		});

		if (error || !authData.user) {
			return fail(400, { error: 'Correo o contraseña incorrectos.', email });
		}

		const userId = authData.user.id;

		const { data: perfil, error: perfilError } = await locals.supabase
			.from('perfiles')
			.select('rol, nombre, correo')
			.eq('id', userId)
			.maybeSingle();

		if (perfilError) {
			await locals.supabase.auth.signOut();
			return fail(500, {
				error: `No se pudo leer el perfil: ${perfilError.message}`,
				email
			});
		}

		if (!perfil) {
			await locals.supabase.auth.signOut();
			return fail(403, {
				error: `Sesión OK (id ${userId.slice(0, 8)}…), pero no se leyó el perfil. Suele ser RLS.`,
				email
			});
		}

		const rol = String(perfil.rol ?? '').trim().toLowerCase();
		if (rol !== 'coordinador') {
			await locals.supabase.auth.signOut();
			return fail(403, {
				error: `Rol leído: "${perfil.rol}". Solo coordinador entra al panel.`,
				email
			});
		}

		redirect(303, '/tablero');
	}
};
