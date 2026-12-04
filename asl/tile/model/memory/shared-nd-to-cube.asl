// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-SHARED-ND-TO-CUBE","surface":"tile","classification":["model","memory","shared-nd-to-cube"],"depends_on":["PTO-TILE-MODEL-DEFINEDNESS-ELEMENTS","PTO-TILE-MODEL-DEFINEDNESS-PACKED-BOUNDARY","PTO-TILE-MODEL-STATE-SHARED-REGISTERS","PTO-TILE-MODEL-STATE-TYPES"]}

type SharedNDToCubeFragment of record {
    valid: boolean,
    origin_row: integer {0..65535},
    valid_rows: integer {0..65535},
    valid_columns: integer {0..65535},
    physical_rows: integer {0..65535},
    physical_columns: integer {0..65535},
    capacity_bytes: integer {0..262144},
    data_type: TileDataType,
    layout: TileLayout
};

pure func EmptySharedNDToCubeFragment() => SharedNDToCubeFragment
begin
    return SharedNDToCubeFragment {
        valid = FALSE,
        origin_row = 0,
        valid_rows = 0,
        valid_columns = 0,
        physical_rows = 0,
        physical_columns = 0,
        capacity_bytes = 0,
        data_type = TileDataType_U8,
        layout = TileLayout_CUBE_M32
    };
end;
