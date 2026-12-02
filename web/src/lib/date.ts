/** Formato dd/mm/aaaa en zona America/Chihuahua */
export function formatFechaMX(iso: string | null | undefined): string {
	if (!iso) return '—';
	const d = new Date(iso.includes('T') ? iso : `${iso}T12:00:00`);
	return new Intl.DateTimeFormat('es-MX', {
		timeZone: 'America/Chihuahua',
		day: '2-digit',
		month: '2-digit',
		year: 'numeric'
	}).format(d);
}

export function formatFechaHoraMX(iso: string | null | undefined): string {
	if (!iso) return '—';
	return new Intl.DateTimeFormat('es-MX', {
		timeZone: 'America/Chihuahua',
		day: '2-digit',
		month: '2-digit',
		year: 'numeric',
		hour: '2-digit',
		minute: '2-digit',
		hour12: false
	}).format(new Date(iso));
}
