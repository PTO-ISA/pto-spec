import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import test from 'node:test';
import path from 'node:path';
import {projectManualAsl} from './manualAsl.ts';

const repositoryRoot = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  '../../../..',
);
const traceability = JSON.parse(readFileSync(
  path.join(repositoryRoot, 'spec/evidence/release-traceability-readiness.json'),
  'utf8',
)) as {units: Array<{id: string; mnemonic: string | null; source: string}>};

test('every mnemonic page projects exact owner-backed ASL', () => {
  const commit = '0123456789abcdef0123456789abcdef01234567';
  const mnemonicUnits = traceability.units.filter((unit) => unit.mnemonic !== null);
  assert.ok(mnemonicUnits.length > 600);

  for (const unit of mnemonicUnits) {
    const projection = projectManualAsl(
      repositoryRoot,
      {commit},
      unit.id,
      unit.source,
    );
    assert.equal(projection.owner, unit.id);
    assert.equal(projection.status, 'complete', `${unit.id} must have complete DOC regions`);
    assert.deepEqual(projection.missingSymbols, []);
    assert.ok(projection.functions.some((region) => region.phase === 'decode'));
    assert.ok(projection.functions.some((region) => region.phase === 'operation'));
    for (const region of projection.functions) {
      const source = readFileSync(path.join(repositoryRoot, region.sourcePath), 'utf8')
        .replace(/\r\n?/g, '\n').split('\n');
      assert.equal(region.text, source.slice(region.startLine - 1, region.endLine).join('\n'));
      assert.equal(region.fragmentSha256, createHash('sha256').update(region.text).digest('hex'));
      if (region.sourceKind === 'body') {
        assert.equal(source[region.startLine - 2].trim(), `// DOC-BEGIN: ${region.phase}`);
        assert.equal(source[region.endLine].trim(), `// DOC-END: ${region.phase}`);
      } else {
        assert.match(region.text, new RegExp(`func ${region.symbol}\\b`));
        assert.equal(region.text.trimEnd().split('\n').at(-1)?.trim(), 'end;');
      }
      if (region.role === 'owner') assert.equal(region.sourcePath, unit.source);
      assert.match(region.sourceUrl, new RegExp(
        `^https://github\\.com/PTO-ISA/pto-spec/blob/${commit}/asl/.+#L\\d+-L\\d+$`,
      ));
      assert.equal(region.sourceSha256.length, 64);
      assert.equal(region.fragmentSha256.length, 64);
      assert.equal(
        region.sourceAssetUrl,
        `/evidence/asl-fragments/${region.fragmentSha256}.asl`,
      );
      assert.ok(region.endLine >= region.startLine);
    }
    for (const reference of projection.references) {
      assert.equal(reference.fragmentSha256.length, 64);
      assert.equal(
        reference.sourceAssetUrl,
        `/evidence/asl-fragments/${reference.fragmentSha256}.asl`,
      );
      assert.match(reference.text ?? '', new RegExp(`(?:func|accessor) ${reference.symbol}\\b`));
      assert.equal(reference.text?.trimEnd().split('\n').at(-1)?.trim(), 'end;');
    }
  }
});

test('floating fused pages include the executed operation and its profile link', () => {
  const commit = '0123456789abcdef0123456789abcdef01234567';
  for (const mnemonic of ['FMADD', 'FMSUB', 'FNMADD', 'FNMSUB']) {
    const unit = traceability.units.find((candidate) => candidate.mnemonic === mnemonic);
    assert.ok(unit, `${mnemonic} unit must exist`);
    const projection = projectManualAsl(repositoryRoot, {commit}, unit.id, unit.source);
    const executed = projection.functions.find((region) => region.phase === 'operation');
    assert.equal(executed?.symbol, `Execute${mnemonic}`);
    assert.equal(executed.sourceKind, 'body');
    assert.match(executed.text, /FPMulAdd/);
    assert.ok(projection.references.some((reference) =>
      reference.symbol === 'FPMulAdd',
    ));
  }
});

test('ADD and C.ADD display consecutive parts of one executed function', () => {
  const commit = '0123456789abcdef0123456789abcdef01234567';
  const dispatcher = readFileSync(
    path.join(repositoryRoot, 'asl/scalar/model/dispatch/alu.asl'), 'utf8',
  );
  for (const [mnemonic, symbol, result] of [
    ['ADD', 'ExecuteADD', 'left + shifted'],
    ['C.ADD', 'ExecuteCADD', 'left + right'],
  ]) {
    const unit = traceability.units.find((candidate) => candidate.mnemonic === mnemonic);
    assert.ok(unit, `${mnemonic} unit must exist`);
    const projection = projectManualAsl(repositoryRoot, {commit}, unit.id, unit.source);
    assert.match(dispatcher, new RegExp(
      `when ScalarOperation_${mnemonic.replace('.', '_')} =>\\s+${symbol}\\(`,
    ));
    assert.equal(projection.functions.length, 2);
    const [decode, operation] = projection.functions;
    assert.equal(decode.phase, 'decode');
    assert.equal(operation.phase, 'operation');
    assert.equal(decode.symbol, symbol);
    assert.equal(operation.symbol, symbol);
    assert.equal(decode.sourceKind, 'body');
    assert.equal(operation.sourceKind, 'body');
    assert.ok(decode.endLine < operation.startLine);
    assert.match(decode.text, /let n = UInt\(SrcL\);/);
    assert.ok(operation.text.includes(result));
    assert.match(operation.text, /Reg5\(d\) = result;/);
    assert.match(projection.references.find(({symbol}) => symbol === 'Reg5')?.text ?? '',
      /^accessor Reg5\(/);
  }
});
