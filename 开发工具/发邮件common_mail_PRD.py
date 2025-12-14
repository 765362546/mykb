#!/usr/bin/python
# -*- coding: UTF-8 -*-
import datetime
import time
import smtplib
from email.mime.text import MIMEText
from email.mime.application import MIMEApplication
from email.mime.multipart import MIMEMultipart
from email.header import Header
import os

sender = ''
receivers = ['','']

smtpserver = '144.0.97.180'
smtpport= '25'
username = ''
password = ''

now=datetime.datetime.now()
yes=now + datetime.timedelta(days=-1)
tjdate=yes.strftime('%Y%m%d')
print (tjdate);
#mh=os.popen('date -d "1 days ago" +%Y%m%d')
#day=mh.read()
#day=day.replace('\n','')
#print day


settle_dt=time.strftime('%Y-%m-%d')
message = MIMEMultipart()
subject = 'object'
message['Subject'] = Header(subject, 'utf-8')
message['From']=sender
#message['To']=receivers[0]
message['To']=','.join(receivers)

f=open("/APS/bpibsbto01/ibsbtoas/YXS/shell/ibs_bat_parallel_compare/result.log",'r')
mail_content=f.read()
message.attach(MIMEText(mail_content, 'plain', 'utf-8'))


# 附件
#att1_filename='tmp.log'
#att1 = MIMEApplication(open('/APS/bpibsbto01/ibsbtoas/YXS/shell/'+att1_filename,'rb').read())
#att1.add_header('Content-Disposition','attachment',filename=att1_filename)
#message.attach(att1)

smtpObj = smtplib.SMTP()
print ("success")
smtpObj.set_debuglevel(1)
smtpObj.connect(smtpserver,smtpport)
smtpObj.login(username, password)

try:
    smtpObj.sendmail(sender, receivers, message.as_string())
    print ("success")
except smtplib.SMTPException:
    print ("Error")

smtpObj.quit()

