import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	if (locals.session && locals.perfil?.rol === 'coordinador') {
		redirect(303, '/tablero');
	}
	if (locals.session) {
		redirect(303, '/login?aviso=rol');
	}
	redirect(303, '/login');
};
