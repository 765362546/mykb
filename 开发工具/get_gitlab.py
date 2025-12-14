#!/bin/python
import requests
import json
import os

# clone某个group下，包含子group下的，所有project

# token
pricateToken="xxxxxx"

# gitlab地址
gitlab_url="http://xxxxx:10080"

# 目标路径
dest_dir="/home/malei/xxx_src/src"

payload={}
headers = {
  'PRIVATE-TOKEN': pricateToken
}


def getProjects(group_id):
  url="{0}/api/v4/groups/{1}/projects?per_page=1000".format(gitlab_url,group_id)
  response = requests.request("GET", url, headers=headers, data=payload)
  resObj=json.loads(response.content)
  projects=[]
  for obj in resObj:
    project={}
    project["id"]=obj["id"]
    project["name"]=obj["path"]
    project["ssh_url_to_repo"]=obj["ssh_url_to_repo"]
    project["http_url_to_repo"]=obj["http_url_to_repo"]
    project["path"]=obj["namespace"]["path"]
    projects.append(project)
  return projects


def getSubGroups(parent_group_id):
  url="{0}/api/v4/groups/{1}/subgroups?per_page=1000".format(gitlab_url,parent_group_id)
  response = requests.request("GET", url, headers=headers, data=payload)
  return json.loads(response.content)


def getAllProjects(group_id):
  projects=getProjects(group_id)
  subGroups=getSubGroups(group_id)
  for group in subGroups:
    subProjects=getProjects(group["id"])
    projects.extend(subProjects)

  os.chdir(dest_dir)
  filename='projects.json'
  with open(filename,'w') as file_obj:
    file_obj.write(json.dumps(projects))
  return projects


def cloneProject(repo_name,repo_url,dest_path):
# repo_name 仓库名 克隆后的文件夹名
# repo_url 仓库地址，可以是ssh的也可以是http的，需要本地配置好权限
# dest_path 目标地址，会进入到这个目录下克隆
  pathExist=os.path.exists(dest_path)
  if not pathExist:
    os.mkdir(dest_path)
  else:
    pathExist=os.path.exists(dest_path+'/'+repo_name)
    if pathExist:
      print(repo_name + "已存在，pull")
      os.chdir(dest_path+'/'+repo_name)
      os.system("git pull {0}".format(repo_url))
      #print("git pull {0}".format(repo_url))
    
    else:
      print(repo_name + "不存在，clone")
      os.chdir(dest_path)
      os.system("git clone {0}".format(repo_url))
      #print("git clone {0}".format(repo_url))

def cloneAllProject(group_id,dest_dir):
  projects=getAllProjects(50)
  #print(json.dumps(projects))
  for project in projects:
    #print(project)
    repo_name=project["name"]
    repo_url=project["ssh_url_to_repo"]
    dest_path= dest_dir + '/' + project["path"]
    print("准备pull {0} 到 {1}".format(repo_name,dest_path))
    cloneProject(repo_name,repo_url,dest_path)


if __name__ == '__main__':
  cloneAllProject(50,dest_dir)


