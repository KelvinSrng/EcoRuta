'use strict';

function toBarrioFields(barrio, actualizadoPorDefecto) {
  const fields = {
    nombreOficial: { stringValue: barrio.nombreOficial },
    estadoConfirmacion: { stringValue: barrio.estadoConfirmacion },
    activo: { booleanValue: Boolean(barrio.activo) },
    nombresAlternativos: {
      arrayValue: {
        values: (barrio.nombresAlternativos || []).map((v) => ({
          stringValue: v,
        })),
      },
    },
  };
  if (barrio.parroquia) {
    fields.parroquia = { stringValue: barrio.parroquia };
  }
  if (barrio.fuente) {
    fields.fuente = { stringValue: barrio.fuente };
  }
  const actualizadoEl = barrio.actualizadoEl ?? actualizadoPorDefecto;
  if (actualizadoEl) {
    fields.actualizadoEl = { timestampValue: actualizadoEl };
  }
  return fields;
}

function toTurnoValue(turno) {
  const fields = {
    diaSemana: { integerValue: String(turno.diaSemana) },
  };
  if (turno.horaInicio) {
    fields.horaInicio = { stringValue: turno.horaInicio };
  }
  if (turno.horaFin) {
    fields.horaFin = { stringValue: turno.horaFin };
  }
  if (turno.nombreFunda) {
    fields.nombreFunda = { stringValue: turno.nombreFunda };
  }
  if (turno.claveColorFunda) {
    fields.claveColorFunda = { stringValue: turno.claveColorFunda };
  }
  if (turno.nota) {
    fields.nota = { stringValue: turno.nota };
  }
  return { mapValue: { fields } };
}

function toHorarioFields(horario, actualizadoPorDefecto) {
  const fields = {
    barrioId: { stringValue: horario.barrioId },
    estadoConfirmacion: { stringValue: horario.estadoConfirmacion },
    activo: { booleanValue: Boolean(horario.activo) },
    turnos: {
      arrayValue: {
        values: (horario.turnos || []).map(toTurnoValue),
      },
    },
  };
  if (horario.fuente) {
    fields.fuente = { stringValue: horario.fuente };
  }
  const actualizadoEl = horario.actualizadoEl ?? actualizadoPorDefecto;
  if (actualizadoEl) {
    fields.actualizadoEl = { timestampValue: actualizadoEl };
  }
  return fields;
}

function toGuiaFundaFields(categoria, actualizadoPorDefecto) {
  const fields = {
    nombreFunda: { stringValue: categoria.nombreFunda },
    esManejoEspecial: { booleanValue: Boolean(categoria.esManejoEspecial) },
    orden: { integerValue: String(categoria.orden ?? 999) },
    residuosIncluidos: {
      arrayValue: {
        values: (categoria.residuosIncluidos || []).map((v) => ({
          stringValue: v,
        })),
      },
    },
    residuosExcluidos: {
      arrayValue: {
        values: (categoria.residuosExcluidos || []).map((v) => ({
          stringValue: v,
        })),
      },
    },
    estadoConfirmacion: { stringValue: categoria.estadoConfirmacion },
    activo: { booleanValue: Boolean(categoria.activo) },
  };
  if (categoria.claveColorFunda) {
    fields.claveColorFunda = { stringValue: categoria.claveColorFunda };
  }
  if (categoria.resumen) {
    fields.resumen = { stringValue: categoria.resumen };
  }
  if (categoria.indicaciones) {
    fields.indicaciones = { stringValue: categoria.indicaciones };
  }
  if (categoria.fuente) {
    fields.fuente = { stringValue: categoria.fuente };
  }
  const actualizadoEl = categoria.actualizadoEl ?? actualizadoPorDefecto;
  if (actualizadoEl) {
    fields.actualizadoEl = { timestampValue: actualizadoEl };
  }
  return fields;
}

function toResiduoFields(residuo, actualizadoPorDefecto) {
  const fields = {
    nombre: { stringValue: residuo.nombre },
    palabrasClave: {
      arrayValue: {
        values: (residuo.palabrasClave || []).map((v) => ({
          stringValue: v,
        })),
      },
    },
    disposicion: { stringValue: residuo.disposicion },
    estadoConfirmacion: { stringValue: residuo.estadoConfirmacion },
    activo: { booleanValue: Boolean(residuo.activo) },
  };
  if (residuo.guiaFundaId) {
    fields.guiaFundaId = { stringValue: residuo.guiaFundaId };
  }
  if (residuo.nombreFunda) {
    fields.nombreFunda = { stringValue: residuo.nombreFunda };
  }
  if (residuo.claveColorFunda) {
    fields.claveColorFunda = { stringValue: residuo.claveColorFunda };
  }
  if (residuo.nota) {
    fields.nota = { stringValue: residuo.nota };
  }
  if (residuo.fuente) {
    fields.fuente = { stringValue: residuo.fuente };
  }
  const actualizadoEl = residuo.actualizadoEl ?? actualizadoPorDefecto;
  if (actualizadoEl) {
    fields.actualizadoEl = { timestampValue: actualizadoEl };
  }
  return fields;
}

function toEstadoRecorridoFields(estado, ahoraMs) {
  const fields = {
    barrioId: { stringValue: estado.barrioId },
    estadoOperativo: { stringValue: estado.estadoOperativo },
    estadoConfirmacion: { stringValue: estado.estadoConfirmacion },
    activo: { booleanValue: Boolean(estado.activo) },
  };
  if (estado.fuente) {
    fields.fuente = { stringValue: estado.fuente };
  }
  if (typeof estado.actualizadoHaceMinutos === 'number') {
    const fecha = new Date(
      ahoraMs - estado.actualizadoHaceMinutos * 60 * 1000
    ).toISOString();
    fields.actualizadoEl = { timestampValue: fecha };
  } else if (estado.actualizadoEl) {
    fields.actualizadoEl = { timestampValue: estado.actualizadoEl };
  }
  if (estado.validoHasta) {
    fields.validoHasta = { timestampValue: estado.validoHasta };
  }
  if (estado.tramoActual) {
    fields.tramoActual = { stringValue: estado.tramoActual };
  }
  if (estado.nombreFunda) {
    fields.nombreFunda = { stringValue: estado.nombreFunda };
  }
  if (estado.claveColorFunda) {
    fields.claveColorFunda = { stringValue: estado.claveColorFunda };
  }
  if (estado.horaEstimadaInicio) {
    fields.horaEstimadaInicio = { stringValue: estado.horaEstimadaInicio };
  }
  if (estado.horaEstimadaFin) {
    fields.horaEstimadaFin = { stringValue: estado.horaEstimadaFin };
  }
  if (estado.notaEstimacion) {
    fields.notaEstimacion = { stringValue: estado.notaEstimacion };
  }
  return fields;
}

async function patchFirestoreDocument({
  baseUrl,
  token,
  coleccion,
  id,
  fields,
}) {
  const url = `${baseUrl}/${coleccion}/${encodeURIComponent(id)}`;
  const response = await fetch(url, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ fields }),
  });
  if (!response.ok) {
    const body = await response.text();
    throw new Error(
      `Fallo al cargar ${coleccion}/${id}: ${response.status} ${body}`
    );
  }
}

module.exports = {
  toBarrioFields,
  toHorarioFields,
  toGuiaFundaFields,
  toResiduoFields,
  toEstadoRecorridoFields,
  patchFirestoreDocument,
};
