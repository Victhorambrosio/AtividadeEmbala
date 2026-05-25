import csv
from datetime import datetime
import os
import sys

ARQUIVO_CSV = 'producao_textil.csv'
ARQUIVO_RELATORIO = 'relatorio_producao.txt'


def gerar_relatorio():
    total_pecas = 0
    total_economia = 0.0
    quantidade_registros = 0
    producao_por_turno = {}
    economia_presente = True

    try:
        with open(ARQUIVO_CSV, mode='r', encoding='utf-8') as arquivo:
            leitor = csv.DictReader(arquivo)

            for linha in leitor:
                # Validar presença das colunas essenciais
                turno = linha.get('turno')
                pecas_str = linha.get('pecas_produzidas')

                if turno is None or pecas_str in (None, ''):
                    # Pula linhas incompletas
                    print(f'Aviso: registro incompleto ignorado -> {linha}')
                    continue

                try:
                    pecas = int(pecas_str)
                except ValueError:
                    print(f'Aviso: valor de peças inválido, ignorando registro -> {linha}')
                    continue

                economia_str = linha.get('economia', '')
                if economia_str in (None, ''):
                    economia = 0.0
                    economia_presente = False
                else:
                    try:
                        economia = float(economia_str)
                    except ValueError:
                        print(f'Aviso: valor de economia inválido, usando 0.0 -> {linha}')
                        economia = 0.0

                total_pecas += pecas
                total_economia += economia
                quantidade_registros += 1

                if turno not in producao_por_turno:
                    producao_por_turno[turno] = {
                        'pecas': 0,
                        'economia': 0.0
                    }

                producao_por_turno[turno]['pecas'] += pecas
                producao_por_turno[turno]['economia'] += economia

        media_pecas = total_pecas / quantidade_registros if quantidade_registros > 0 else 0

        with open(ARQUIVO_RELATORIO, mode='w', encoding='utf-8') as relatorio:
            relatorio.write('========================================\n')
            relatorio.write(' RELATÓRIO DE PRODUÇÃO - EMBALA BRASIL\n')
            relatorio.write('========================================\n\n')

            relatorio.write(f'Data do relatório: {datetime.now().strftime("%d/%m/%Y %H:%M:%S")}\n\n')

            relatorio.write('RESUMO GERAL\n')
            relatorio.write('----------------------------------------\n')
            relatorio.write(f'Total de registros analisados: {quantidade_registros}\n')
            relatorio.write(f'Total de peças produzidas: {total_pecas}\n')
            relatorio.write(f'Média de peças produzidas: {media_pecas:.2f}\n')
            relatorio.write(f'Economia total gerada: R$ {total_economia:.2f}\n\n')

            relatorio.write('PRODUÇÃO POR TURNO\n')
            relatorio.write('----------------------------------------\n')

            for turno, dados in producao_por_turno.items():
                relatorio.write(f'\nTurno: {turno}\n')
                relatorio.write(f'Peças produzidas: {dados["pecas"]}\n')
                relatorio.write(f'Economia gerada: R$ {dados["economia"]:.2f}\n')

            if not economia_presente:
                relatorio.write('\nObservação: coluna "economia" não encontrada no CSV; todos os valores de economia foram considerados 0.0.\n')

            relatorio.write('\n========================================\n')
            relatorio.write(' Relatório gerado automaticamente pelo\n')
            relatorio.write(' Sistema de Monitoramento Industrial\n')
            relatorio.write('========================================\n')

        print('Relatório gerado com sucesso!')
        print(f'Arquivo salvo como: {ARQUIVO_RELATORIO}')

        try:
            if os.name == 'nt':
                os.startfile(ARQUIVO_RELATORIO)
            else:
                opener = 'open' if sys.platform == 'darwin' else 'xdg-open'
                os.system(f'{opener} "{ARQUIVO_RELATORIO}"')
        except Exception as e:
            print(f'Não foi possível abrir o arquivo automaticamente: {e}')

    except FileNotFoundError:
        print(f'Erro: O arquivo {ARQUIVO_CSV} não foi encontrado.')

    except KeyError as erro:
        print(f'Erro: Coluna inválida no CSV -> {erro}')

    except ValueError:
        print('Erro: Verifique se os valores numéricos do CSV estão corretos.')

    except Exception as erro:
        print(f'Erro inesperado: {erro}')


if __name__ == '__main__':
    gerar_relatorio()
