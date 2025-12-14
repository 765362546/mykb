#!/bin/bash

# === 配置项 ===
DB_HOST=$(awk '/^kolla_internal_vip_address/{print $2}' /etc/kolla/globals.yml |sed 's/"//g')
DB_USER="root"
DB_PASS=$(awk '/^database_password/{print $2}' /etc/kolla/passwords.yml)

DB_NAME="keystone"
DOMAIN_ID="default"  # 通常是 'default'，可根据实际 Keystone 配置修改

# === 参数检查 ===
if [ $# -ne 2 ]; then
  echo "用法: $0 <用户名> <新密码>"
  exit 1
fi

USERNAME="$1"
NEW_PASSWORD="$2"
# 注: 密码中如果有特殊字符，请使用单引号

echo "[INFO] 开始修改 Keystone 用户 [$USERNAME] 的密码..."

# === 获取 user_id 和 local_user_id ===
read USER_ID LOCAL_USER_ID <<< $(mysql -u"$DB_USER" -p"$DB_PASS" -h "$DB_HOST" -N -e "
  SELECT user_id, id FROM ${DB_NAME}.local_user 
  WHERE name='${USERNAME}' AND domain_id='${DOMAIN_ID}';
")

if [ -z "$USER_ID" ] || [ -z "$LOCAL_USER_ID" ]; then
  echo "[ERROR] 未找到用户名为 '$USERNAME' 的本地用户（domain_id='$DOMAIN_ID'）"
  exit 1
fi

echo "[INFO] user_id=$USER_ID, local_user_id=$LOCAL_USER_ID"

# === 生成 bcrypt 加密密码 ===
PASSWORD_HASH=$(python3 -c "import bcrypt; print(bcrypt.hashpw(b'$NEW_PASSWORD', bcrypt.gensalt()).decode())")


# === 备份旧密码记录===
echo "[INFO] 备份旧密码到 ${USERNAME}.bak.txt ..."
mysql -u"$DB_USER" -p"$DB_PASS" -h "$DB_HOST" -e "
  SELECT * FROM ${DB_NAME}.password WHERE local_user_id=${LOCAL_USER_ID};
" >> ${USERNAME}.$(date +%s).bak.txt

# === 删除旧密码记录===
echo "[INFO] 删除旧密码..."
mysql -u"$DB_USER" -p"$DB_PASS" -h "$DB_HOST" -e "
  DELETE FROM ${DB_NAME}.password WHERE local_user_id=${LOCAL_USER_ID};
"

# === 插入新密码记录 ===
echo "[INFO] 插入新密码..."
mysql -u"$DB_USER" -p"$DB_PASS" -h "$DB_HOST" -e "
  INSERT INTO ${DB_NAME}.password (
    id, local_user_id, password_hash, created_at, self_service, created_at_int
  ) VALUES (
    NULL, $LOCAL_USER_ID, '$PASSWORD_HASH', NOW(), 1, UNIX_TIMESTAMP(NOW())
  );
"
echo "[SUCCESS] 用户 [$USERNAME] 密码修改完成,请登陆web页面再次修改，以更新数据中的时间"
