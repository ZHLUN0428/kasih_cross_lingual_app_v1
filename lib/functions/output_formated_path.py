import os

# 指定目录路径
folder_path = "assets/resource/sentences/medical"

# 获取目录中的所有文件
file_list = os.listdir(folder_path)

# 创建一个包含图像路径的列表
image_list = []

# 找到以'.png'扩展名结尾的文件，并将它们添加到列表中
for file in file_list:
    if file.endswith('.png'):
        image_path = os.path.join(folder_path, file)
        image_list.append({'urlImage': image_path.replace('\\', '/')})

# 打印包含图像路径的列表，按照您的格式
for image_dict in image_list:
    print(str(image_dict).replace("'", "\"") + ",")
