export type UserRole = 'coordinador' | 'tecnico';
export type OrdenEstado = 'ASIGNADA' | 'EN_SITIO' | 'COMPLETADA' | 'CANCELADA';
export type EvidenciaEtiqueta = 'Antes' | 'Despues';

export interface Perfil {
	id: string;
	nombre: string;
	correo: string;
	rol: UserRole;
}

export interface Planta {
	id: string;
	nombre: string;
	cliente: string;
	correo_contacto: string;
	direccion: string;
	latitud: number;
	longitud: number;
	geocerca_metros: number;
	created_at?: string;
}

export interface Orden {
	id: string;
	folio: string;
	planta_id: string;
	tecnico_id: string;
	descripcion: string;
	fecha_programada: string;
	estado: OrdenEstado;
	clima_temp_max: number | null;
	clima_temp_min: number | null;
	clima_prob_lluvia: number | null;
	clima_disponible: boolean;
	hora_llegada: string | null;
	lat_llegada: number | null;
	lng_llegada: number | null;
	hora_cierre: string | null;
	notas: string | null;
	reporte_enviado_en: string | null;
	motivo_cancelacion: string | null;
	created_at?: string;
	plantas?: Planta;
	perfiles?: Pick<Perfil, 'id' | 'nombre' | 'correo'>;
	evidencias?: Evidencia[];
}

export interface Evidencia {
	id: string;
	orden_id: string;
	etiqueta: EvidenciaEtiqueta;
	storage_path: string;
	created_at?: string;
}

export const ESTADO_COLOR: Record<OrdenEstado, string> = {
	ASIGNADA: 'bg-blue-100 text-blue-800 border-blue-300',
	EN_SITIO: 'bg-orange-100 text-orange-800 border-orange-300',
	COMPLETADA: 'bg-green-100 text-green-800 border-green-300',
	CANCELADA: 'bg-gray-100 text-gray-700 border-gray-300'
};
