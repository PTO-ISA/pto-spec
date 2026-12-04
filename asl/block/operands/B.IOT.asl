// PTO-INSTRUCTION: {"assembly":["B.IOT SrcTile0.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0.reuse, SrcTile1.reuse, mask=PE_MASK, <last>","B.IOT SrcTile0.reuse, SrcTile1.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0.reuse, mask=PE_MASK, <last>","B.IOT mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0, SrcTile1, mask=PE_MASK, <last>","B.IOT SrcTile0.reuse, SrcTile1, mask=PE_MASK, <last>","B.IOT SrcTile0, SrcTile1.reuse, mask=PE_MASK, <last>","B.IOT SrcTile0, SrcTile1, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0.reuse, SrcTile1, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0, SrcTile1.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0, mask=PE_MASK, <last>","B.IOT SrcTile0, mask=PE_MASK, <last>, ->DstTile<SizeCode>"],"block":[],"catalog_indices":[8,9,10,11,12,96,97,98,99,100,101,102,103],"catalog_records":[{"asm":"B.IOT SrcTile0.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[1,2,3,4,5,6,7,8,9,10]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DstTile","operator":"one-of","values":[0,1,2,3]}],"encoding":[{"index":0,"mask":"0xfc00707f","match":"0x00005013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"DstTile","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_iot_32_10db6db84f5d","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0.reuse, SrcTile1.reuse, mask=PE_MASK, <last>","constraints":[{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0x0007f1ff","match":"0x00004013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_iot_32_2c07e7177fad","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0.reuse, SrcTile1.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[1,2,3,4,5,6,7,8,9,10]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DstTile","operator":"one-of","values":[0,1,2,3]}],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00004013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"DstTile","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_iot_32_8b8bce6bffe8","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0.reuse, mask=PE_MASK, <last>","constraints":[{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0xfc07f1ff","match":"0x00005013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_iot_32_c11eb189dd83","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT mask=PE_MASK, <last>, ->DstTile<SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[1,2,3,4,5,6,7,8,9,10]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DstTile","operator":"one-of","values":[0,1,2,3]}],"encoding":[{"index":0,"mask":"0xfff0707f","match":"0x00006013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"DstTile","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_iot_32_efa0fe3fe49a","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0, SrcTile1, mask=PE_MASK, <last>","constraints":[{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0x0007f1ff","match":"0x00002013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_iot_32_ll_src","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0.reuse, SrcTile1, mask=PE_MASK, <last>","constraints":[{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0x0007f1ff","match":"0x00003013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_iot_32_rl_src","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0, SrcTile1.reuse, mask=PE_MASK, <last>","constraints":[{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0x0007f1ff","match":"0x00007013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_iot_32_lr_src","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0, SrcTile1, mask=PE_MASK, <last>, ->DstTile<SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[1,2,3,4,5,6,7,8,9,10]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DstTile","operator":"one-of","values":[0,1,2,3]}],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00002013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"DstTile","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_iot_32_ll_dst","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0.reuse, SrcTile1, mask=PE_MASK, <last>, ->DstTile<SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[1,2,3,4,5,6,7,8,9,10]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DstTile","operator":"one-of","values":[0,1,2,3]}],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00003013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"DstTile","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_iot_32_rl_dst","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0, SrcTile1.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[1,2,3,4,5,6,7,8,9,10]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DstTile","operator":"one-of","values":[0,1,2,3]}],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00007013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile1","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"DstTile","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_iot_32_lr_dst","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0, mask=PE_MASK, <last>","constraints":[{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0xfc07f1ff","match":"0x04005013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_iot_32_last_src","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]},{"asm":"B.IOT SrcTile0, mask=PE_MASK, <last>, ->DstTile<SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[1,2,3,4,5,6,7,8,9,10]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DstTile","operator":"one-of","values":[0,1,2,3]}],"encoding":[{"index":0,"mask":"0xfc00707f","match":"0x04005013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcTile0","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"L","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"DstTile","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_iot_32_last_dst","length_bits":32,"mnemonic":"B.IOT","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleTileIO","semantic_summary":"Bind ordered relative Local Tile sources and renamed destinations; each T/U/M/N #1 source names the newest published generation of that hand.","status":"accepted","state_effects":[]}],"classification":["operands"],"contract":{"block_composition":["Header command after BSTART and before the first body instruction. One or more effective B.IOT instructions form an ordered sequence whose final effective instruction has L=1."],"canonical_assembly":["B.IOT SrcTile0.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0.reuse, SrcTile1.reuse, mask=PE_MASK, <last>","B.IOT SrcTile0.reuse, SrcTile1.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0.reuse, mask=PE_MASK, <last>","B.IOT mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0, SrcTile1, mask=PE_MASK, <last>","B.IOT SrcTile0.reuse, SrcTile1, mask=PE_MASK, <last>","B.IOT SrcTile0, SrcTile1.reuse, mask=PE_MASK, <last>","B.IOT SrcTile0, SrcTile1, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0.reuse, SrcTile1, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0, SrcTile1.reuse, mask=PE_MASK, <last>, ->DstTile<SizeCode>","B.IOT SrcTile0, mask=PE_MASK, <last>","B.IOT SrcTile0, mask=PE_MASK, <last>, ->DstTile<SizeCode>"],"defaults":["PEMode is a three-bit encoding expanded by the common profile decoder to the fixed four-PE semantic mask: 000 none, 001 PE0, 010 PE1, 011 PE2, 100 PE3, 101 PE0+PE1, 110 PE0+PE1+PE2, and 111 all four PEs.","SizeCode=0 is the source-only encoding and never allocates; destination forms require SizeCode=1..10 for 128 B, 256 B, 512 B, 1 KiB, 2 KiB, 4 KiB, 8 KiB, 16 KiB, 32 KiB, and 64 KiB per participating PE.","PEMode=000 decodes to no participating PE and is a strict no-op before placement, duplicate, schema, allocation, descriptor, memory, and downstream fault checks.","T#1, U#1, M#1, and N#1 name the newest published generation in their hand; increasing indices select progressively older live generations. Direct model TileIndex values are resolved physical identities and are not encoded relative selectors.","Each source suffix is independent: explicit .reuse retains the selected-PE payload; omission marks last-use. Every pre-change word decodes with .reuse. Two-source funct3 100/010/011/111 encode reuse/reuse, last/last, reuse/last, and last/reuse respectively; one-source bit 26 encodes reuse when zero and last-use when one."],"encoding_class":"standalone-encoded","examples":["B.IOT SrcTile0, mask=PE_MASK, <last>, ->DstTile<SizeCode>"],"exceptions":["Reserved instruction bits and malformed field combinations raise Fault_IllegalInstruction before architectural effects.","A participating B.IOT outside an active header, a duplicate binding, a fifth effective binding, a role mismatch, or an unsupported SizeCode raises the applicable fault before changing the stream.","A mismatched effective decoded PE mask, incompatible destination descriptor, mask expansion, or operation-schema mismatch raises Fault_TileLegality before tile state changes.","PEMode=000 is a strict no-op and cannot raise a downstream schema, duplicate, allocation, descriptor, or memory fault.","A source whose selected-PE payload was consumed raises Fault_TileLegality before source reads or effects. A Local B.ASSEMBLE ParentRef encoded as last-use raises Fault_TileLegality before modifier effects."],"field_contracts":{},"field_zero_meanings":{"SrcTile0":"Code zero names T#1, the newest published T-hand generation.","SrcTile1":"Code zero names T#1, the newest published T-hand generation.","L":"Encoded zero leaves the B.IOT sequence open; encoded one closes the sequence after this effective binding and does not end any source lifetime.","SizeCode":"Encoded zero selects the source-only form and never allocates; it is reserved in destination forms.","PEMode":"Encoded zero decodes to mask 0000 and makes B.IOT a strict no-op.","DstTile":"Code zero selects the T destination hand; successful publication pushes the new generation to T#1."},"legality":["The three-bit PEMode field accepts all eight encodings and the common profile decoder expands them exactly to the fixed four-PE semantic mask table.","Source-only forms require SizeCode=0 and fix instruction bits 7..8 to zero; a non-zero value in those bits is reserved. Destination forms require SizeCode=1..10; codes 11..15 are reserved for Local B.IOT.","PEMode=000 is accepted as the strict no-effect source-bearing encoding; a nonzero decoded mask is a four-PE predicate shared by every effective binding in the block.","A participating B.IOT is legal only after BSTART and before the block body. At most four effective Local bindings are accepted in encoded order.","The selected operation schema determines ordered Local source and destination roles and must agree with the form fields and SizeCode role.","Every encoded Local source is resolved against the published pre-operation relative map. An unavailable relative generation raises Fault_TileLegality before source reads, allocation, or operation effects.","Every ordinary Local source independently carries reuse. Duplicate occurrences resolving to one generation aggregate retain-dominantly per participating PE; any reuse occurrence retains payload, and only all-last-use occurrences consume it."],"memory_effects":["none"],"operands":[{"field":"SrcTile0","role":"first relative Local source, newest-first within its encoded hand"},{"field":"SrcTile1","role":"second relative Local source, newest-first within its encoded hand"},{"field":"SrcTile0.reuse/SrcTile1.reuse","role":"per-source payload lifetime: explicit suffix retains; omission marks last-use"},{"field":"L","role":"effective-binding sequence terminator; not a source-lifetime marker"},{"field":"SizeCode","role":"source-only zero or destination capacity code 1..10: 128 B..64 KiB per participating PE"},{"field":"PEMode","role":"three-bit encoded participation mode expanded by the common decoder to a four-PE semantic mask"},{"field":"DstTile","role":"destination hand selector whose publication pushes a new #1 generation"}],"ordering":["Resolve all relative sources against the published pre-operation hand order before allocating or publishing any destination. Successful destinations publish in B.IOT order; each later same-hand destination becomes the newer #1 generation.","B.IOT bindings are consumed in encoded order. L=1 closes the sequence after the current effective binding; a later effective B.IOT raises Illegal Block Exception before effects.","After successful non-squashed completion, last-use consumes the complete selected-PE payload backing while retaining the vtag, epoch, descriptor, hand, and relative-order entry. Fault, retry, squash, and PEMode=000 preserve payload lifetime."],"standalone_opcode":true,"state_effects":["The common PE-mode decoder expands PEMode once to the semantic four-PE mask used by every effective Local binding.","A zero decoded mask is a strict no-op. A successful last-use source consumes selected-PE payload capacity without removing its generation identity; a reuse source preserves it. A successful destination atomically updates selected payload quarters and a compatible persistent descriptor.","The selected operation defines publication and ordering. Its first write fixes the allocation mask; later writes may update only a subset with a compatible descriptor and cannot expand the mask.","Successful destination publication pushes a new generation at #1 of the selected T/U/M/N hand and shifts older live generations toward #16 without modifying their descriptor or payload."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-DISPATCH-DECODE","PTO-BLOCK-MODEL-DISPATCH-SCALAR-SCHEMA","PTO-BLOCK-MODEL-OPERANDS-TILE-BINDINGS","PTO-BLOCK-MODEL-OPERANDS-SHARED-BINDINGS","PTO-BLOCK-MODEL-OPERANDS-RANGE-MODIFIERS"],"id":"PTO-BLOCK-B-IOT","mnemonic":"B.IOT","summary":"Bind ordered relative Local Tile sources with independent last-use markers and renamed destinations while retaining virtual generation identity.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-B-IOT-STREAM-001
// ndf: kind=contract level=L1 layer=block status=accepted
// A participating B.IOT sequence MUST use one common decoded PE mask, MUST
// terminate exactly once with L, MUST reject a fifth effective record before
// binding, and MUST allocate a new descriptor for each destination. PEMode=000
// MUST decode to zero, contribute no effective record, and suppress placement,
// schema, and effect checks. A participating TGPR2T B.IOT MUST raise
// Fault_BundleControl before binding if its required B.IOR records are
// physically separated. Destination SizeCode 1..10 MUST encode 128 B
// through 64 KiB and MUST charge the encoded capacity independently to each
// selected PE's 256 KiB Local pool; codes 11..15 MUST remain reserved.
// Every source selector MUST resolve newest-first within its encoded T/U/M/N
// hand before destination allocation. An eligible Local CUBE_M16/CUBE_M32
// schema MAY append exactly one explicit ExecutionMaskTile as the final Local
// source role after every operation-owned source, including selection and
// operation-owned predicate Tiles. It occupies one existing source slot and
// MUST remain within the current four-effective-record limit. It is separately
// typed and MUST NOT be
// checked or consumed as a numeric operation source. The final effective
// record still has L=1 and carries any destination on that record; earlier
// records have L=0. A Local continuation may consume at most seven ordinary
// data-source bindings plus one final source-form AssembleParentRef; the
// ParentRef occupies one physical slot but is removed before operation
// source-schema handling, and MUST encode reuse. Each successfully published destination MUST become
// #1 of its selected hand while existing source generations persist and shift
// toward older relative indices. Missing, duplicate, misplaced, unsupported,
// or surplus ExecutionMask bindings MUST reject before allocation or effects.
// Each ordinary source MUST independently encode reuse; omission means
// last-use. Successful last-use MUST consume only the executing selected PE's
// payload backing, retain its relative generation, and preserve peer banks.
// Duplicate occurrences aggregate retain-dominantly per generation and PE.
// Separately typed ExecutionMask carriers retain their existing lifetime.
// NDF-END: PTO-B-IOT-STREAM-001
readonly func BIOTEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_b_iot_32_10db6db84f5d) ||
           (operation == CommandOperation_b_iot_32_2c07e7177fad) ||
           (operation == CommandOperation_b_iot_32_8b8bce6bffe8) ||
           (operation == CommandOperation_b_iot_32_c11eb189dd83) ||
           (operation == CommandOperation_b_iot_32_efa0fe3fe49a) ||
           (operation == CommandOperation_b_iot_32_ll_src) ||
           (operation == CommandOperation_b_iot_32_rl_src) ||
           (operation == CommandOperation_b_iot_32_lr_src) ||
           (operation == CommandOperation_b_iot_32_ll_dst) ||
           (operation == CommandOperation_b_iot_32_rl_dst) ||
           (operation == CommandOperation_b_iot_32_lr_dst) ||
           (operation == CommandOperation_b_iot_32_last_src) ||
           (operation == CommandOperation_b_iot_32_last_dst);
end;
// Complete-bundle matrix consumers use the compact Local stream documented by
// PTO-BLOCK-MODEL-DISPATCH-TILE-SCHEMA and
// spec/evidence/bundle-command-totality.json: existing mathematical sources,
// optional RowMaxIn, vector QuantParam, vector PReLUParam, then D followed by
// optional RowMaxOut and GroupMaxOut.  The carrier is bounded at eight source
// and three destination ordinals; static operation catalogs remain unchanged.
pure func BIOTCompleteBundleLocalSourceCapacity() => integer
begin
    return 8;
end;

pure func BIOTCompleteBundleLocalDestinationCapacity() => integer
begin
    return 3;
end;

pure func BIOTZeroMaskNoEffect(
    pe_mask: bits(4)) => boolean
begin
    return pe_mask == Zeros{4};
end;

pure func BIOTSource0Reuse(
    operation: CommandOperation) => boolean
begin
    return operation == CommandOperation_b_iot_32_10db6db84f5d ||
           operation == CommandOperation_b_iot_32_2c07e7177fad ||
           operation == CommandOperation_b_iot_32_8b8bce6bffe8 ||
           operation == CommandOperation_b_iot_32_c11eb189dd83 ||
           operation == CommandOperation_b_iot_32_rl_src ||
           operation == CommandOperation_b_iot_32_rl_dst;
end;

pure func BIOTSource1Reuse(
    operation: CommandOperation) => boolean
begin
    return operation == CommandOperation_b_iot_32_2c07e7177fad ||
           operation == CommandOperation_b_iot_32_8b8bce6bffe8 ||
           operation == CommandOperation_b_iot_32_lr_src ||
           operation == CommandOperation_b_iot_32_lr_dst;
end;

pure func BIOTHasMaskOnlySharedCompanion() => boolean
begin
    return FALSE;
end;

pure func BIOTPerPECapacity(
    size_code: integer {1..10}) => integer
begin
    return TileSizeCodeBytes(size_code);
end;

pure func BIOTCoreCapacity(
    size_code: integer {1..10}, pe_mask: bits(4)) => integer
begin
    return TileCoreAllocationBytes(pe_mask,
        BIOTPerPECapacity(size_code));
end;

readonly func BIOTHandler() => CommandSemanticHandler
begin
    return CommandHandler_BindBundleTileIO;
end;

// The return value identifies the zero-participation path, which retires
// directly in the command dispatcher.
func ExecuteBIOT(instruction: bits(64),
                 form: integer {0..PTO_COMMAND_FORM_COUNT-1}) => boolean
begin
    // DOC-BEGIN: decode
    let has_src0 = CommandOperandPresent(form, CommandField_SrcTile0);
    let has_src1 = CommandOperandPresent(form, CommandField_SrcTile1);
    let has_dst = CommandOperandPresent(form, CommandField_DstTile);
    let encoded_size = CommandDecodedSmall(
        instruction, form, CommandField_SizeCode);
    if (!has_dst && encoded_size != 0) ||
       (has_dst && !LocalTileSizeCodeIsLegal(encoded_size)) then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return FALSE;
    end;

    let src0 = if has_src0 then
        CommandDecodedTile(instruction, form, CommandField_SrcTile0) else 0;
    let src1 = if has_src1 then
        CommandDecodedTile(instruction, form, CommandField_SrcTile1) else 0;
    let dst = if has_dst then
        CommandDecodedTile(instruction, form, CommandField_DstTile) else 0;
    let size = if has_dst then encoded_size else 0;
    let mask = PEMaskOfPEMode(DecodeCommandOperandRaw(
        instruction, form, CommandField_PEMode)[2:0]);
    let operation = CommandOperationOfForm(form);
    let reuse0 = BIOTSource0Reuse(operation);
    let reuse1 = BIOTSource1Reuse(operation);
    let last = CommandOperandPresent(form, CommandField_L) &&
        CommandDecodedBool(instruction, form, CommandField_L);
    // DOC-END: decode

    // DOC-BEGIN: operation
    if mask == Zeros{4} then
        if _BundleActive && !_BundleBodyActive then
            _BundleZeroParticipationSeen = TRUE;
            OpenBundleRangeTileGroup(TRUE, has_src0, has_src1, has_dst);
        end;
        return TRUE;
    end;

    if BundleTGPR2TSelected() &&
       !BundleTGPR2TScalarBindingsReadyForDestination() then
        SetFault(Fault_BundleControl, ReadTPC());
        return FALSE;
    end;
    if !_BundleActive || _BundleBodyActive || BundleTileBindingSequenceClosed() then
        SetFault(Fault_BundleControl, ReadTPC());
        return FALSE;
    end;
    if !BundleTileMaskCanAppend(mask) || (has_dst && size == 0) ||
       BundleTileBindingCount() >= 4 then
        SetFault(Fault_TileLegality, ReadTPC());
        return FALSE;
    end;

    AddBundleTileBindingWithReuse(has_dst, dst, size, mask,
        has_src0, has_src1, src0, src1, reuse0, reuse1, last);
    if _LastFault != Fault_None then return FALSE; end;
    MarkBundleTileBindingSourcesRelative(
        BundleTileBindingLastIndex() as BundleTileBindingIndex);
    OpenBundleRangeTileGroup(FALSE, has_src0, has_src1, has_dst);
    return FALSE;
    // DOC-END: operation
end;
