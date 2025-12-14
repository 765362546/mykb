#!/bin/env python
# -*- coding: UTF-8 -*-
import json
import requests

#params = (
#    ('private_token', 'bUbfyorDmuruncCAz5LG'),
#)
#response = requests.get('http://172.16.35.15:10080/api/v4/projects', params=params)

with open('conf.json', 'r') as load_f:
    data = json.load(load_f)
