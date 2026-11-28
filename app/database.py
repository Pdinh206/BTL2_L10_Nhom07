import json
import os
import re
import subprocess


class DatabaseError(Exception):
    def __init__(self, message, business=False):
        super().__init__(message)
        self.business = business


def run_sql(sql, *, raw=True):
    env = os.environ.copy()
    if "DB_PASSWORD" in env:
        env["MYSQL_PWD"] = env.pop("DB_PASSWORD")

    memory_name = os.getenv("MYSQL_SHARED_MEMORY")
    transport = (
        ["--protocol=MEMORY", "--shared-memory-base-name=" + memory_name]
        if memory_name else [
            "--protocol=TCP", "--host=" + os.getenv("DB_HOST", "127.0.0.1"),
            "--port=" + os.getenv("DB_PORT", "3306"),
        ]
    )
    command = [
        # Bỏ --no-login-paths: tùy chọn này chỉ có từ MySQL 8.4, MySQL 8.0 báo lỗi "unknown option".
        os.getenv("MYSQL_BIN", "mysql"), "--no-defaults", *transport,
        "--user=" + os.getenv("DB_USER", "root"),
        "--database=" + os.getenv("DB_NAME", "cellphones_btl2"), "--connect-timeout=4",
        "--default-character-set=utf8mb4", "--binary-mode", "--batch",
    ]
    if raw:
        command.extend(["--raw", "--skip-column-names"])
    try:
        result = subprocess.run(command, input=sql.encode("utf8"), capture_output=True, timeout=15)
    except FileNotFoundError as exc:
        raise DatabaseError("Chưa tìm thấy mysql. Hãy đặt MYSQL_BIN trỏ đến mysql.exe.") from exc
    except (OSError, subprocess.TimeoutExpired) as exc:
        raise DatabaseError("Không kết nối được MySQL. Hãy kiểm tra cấu hình và thử lại.") from exc

    if result.returncode:
        problem = result.stderr.decode("utf8", errors="replace")
        error = re.search(r"(?m)^ERROR (\d+) \((\w+)\)(?: at line \d+)?: (.+)$", problem)
        if error and error[2] == "45000":
            raise DatabaseError(error[3].strip(), business=True)
        if error and error[1] == "1062":
            raise DatabaseError("SKU hoặc phiên bản sản phẩm đã tồn tại.", business=True)
        code = f" (mã {error[1]})" if error else ""
        raise DatabaseError(f"MySQL chưa hoàn tất thao tác{code}. Hãy kiểm tra kết nối và CSDL.")
    return result.stdout.decode("utf8")


def sql_literal(value):
    if value is None:
        return "NULL"
    if type(value) is int:
        return str(value)
    # A UTF-8 hex literal keeps form text out of SQL and mysql client syntax.
    if value == "":
        return "_utf8mb4''"
    return "_utf8mb4 0x" + value.encode("utf8").hex()


def rows(query, *parameters):
    sql = query % tuple(sql_literal(value) for value in parameters) if parameters else query
    return [json.loads(row) for row in run_sql(sql + ";").split("\n") if row]


def call(procedure, *parameters):
    arguments = ", ".join(sql_literal(value) for value in parameters)
    # The name comes from fixed application code. A transaction covers child
    # rows removed by sp_XoaSanPham as well as the product row.
    output = run_sql(f"START TRANSACTION; CALL {procedure}({arguments}); COMMIT;")
    product_id, _, message = output.rstrip("\r\n").partition("\t")
    return int(product_id), message


def procedure_rows(procedure, *parameters):
    arguments = ", ".join(sql_literal(value) for value in parameters)
    # Escaped batch output keeps embedded tabs and newlines inside one field.
    output = run_sql(f"CALL {procedure}({arguments});", raw=False)
    if not output:
        return []
    lines = output.rstrip("\r\n").split("\n")
    columns = lines[0].removesuffix("\r").split("\t")
    escapes = {"0": "\0", "n": "\n", "t": "\t", "\\": "\\"}
    return [
        dict(zip(columns, (
            re.sub(r"\\([0nt\\])", lambda match: escapes[match[1]], value)
            for value in line.removesuffix("\r").split("\t")
        ), strict=True))
        for line in lines[1:]
    ]
