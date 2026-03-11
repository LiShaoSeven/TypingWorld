# TYPINGWORLD使用指南

##### 1.基础使用

typingworld是一款打字游戏。
游戏拥有默认模式和快打模式，区别在于快打模式拥有时间限制。  
打出的句子由程序生成，但是也可以使用自定义句子。  
本作的亮点在于高度自定义的功能。本文就是用于介绍自定义功能。

 
##### 2.调整设置

音量的设置按钮在主界面"开始游戏"右边，通过一个滑块调整音量。
调试页、信息栏和视觉效果的开关在游戏界面右上角。

##### 3.文件结构

typingworld的文件结构大致如此，除主程序和数据文件之外的文件都会自动生成：

- TypingWorld.exe - 主程序
- TypingWorld.pck - 程序数据文件
- config.cfg - 常规配置文件
- Sentence - 句子文件夹
- Music - 音乐文件
- Background - 背景动画
- Sound - 音效

##### 4.调整句子

默认句子是由程序生成的。
如果你不满意，可以使用自定义的句子
这被放在`Sentence/Sentence.txt`文件内。
在该文件内，每句一行，每行一句。使用英语撰写自定义句子。   
文件内提供了一份句子和翻译文件，你可以据此研究。  
需要注意：  

不建议出现不支持的字符
（一个判断的依据是ASCLL码表。未出现的字符不支持，例如中文）  

不建议出现太长的句子（108字符）

出现这些情况时：程序会弹窗提示。如果你希望禁止检查这个方面，请空出一行并输入:
><DISABLELONGLINECHECK>
>
><DISABLECHECKUNDEFINECHAR>

`<DISABLELONGLINECHECK>`可以禁止程序检查这行之后的超过108字符的行。  
`<DISABLECHECKUNDEFINECHAR>`可以禁止程序检查这行之后的不支持的字符。

另外，文件大小超过180 * 1024 * 1024的文件（180MB）会被拒绝加载。  

翻译文本是特别用于需要注释/翻译的打字内容。例如你可以加载英语课程内容，一边练习打字一边练习英语。  
未自定义句子或未提供翻译文本的情况下，翻译文字不会出现。   

翻译文本的文件在`Sentence/Translate.txt`里。
同样是一句一行，一行一句，每行与句子文件对应。
需要注意的是，翻译文件不限制字符使用，也不限制长度大小。若行数少于句子文件，会补齐成空行。多出的行会被忽略。  

您可以自定义显示打字内容标签的颜色，通过在Sentence文件夹建立modulate文件：  
创建一个文件后缀为`.modulate`的文件，文件名必须设置成一个8位颜色代码。默认值为ffffffff。  

示例：
>ffffffff.modulate (不透明白色）  
>ffff0032.modulate（几乎全透明淡黄）

##### 5.调整背景图片

背景图片是一个序列帧动画，存储在`Background`文件夹里。  
自定义序列帧需要把一段帧图片按顺序命名，放入文件夹即可。
支持的图片格式：
>"png","jpg","jpeg","bmp","tga","webp","svg"   

可配置的其他参数：  

- waittime 帧切换间隔
- modulate 颜色

waittime：  
创建一个文件后缀为`.waittime`的文件，文件名设置成一个非0正数（单位：秒）即可应用。默认值为1秒。  

示例：
>0.25.waittime  
>0.1.waittime   

modulate:
创建一个文件后缀为`.modulate`的文件，文件名必须设置成一个8位颜色代码。默认值为ffffff64。  

示例：
>ffffffff.modulate (不透明白色）  
>ffff0032.modulate（几乎全透明淡黄）

提示：这个选项一般用于调整透明度。因为过亮的图片会导致文字模糊。   

##### 6.音效设置

目前的音效有且只有一种：键盘按下声。  
支持的音频格式：
>"ogg","mp3","wav"   

将录制的声音放入`Sounds`文件夹并命名为`keypress.你的音频文件后缀`即可应用。

##### 7.歌曲设置

typingworld的歌曲功能支持多歌按指定顺序播放/随机播放。适合在游戏过程中听歌，也可以挂在后台播放。   
音乐文件存储在`Music`文件夹里。  
同时，支持正在播放提示。信息会插入到翻译文本的位置，并将其替换。   
只能再次加载新翻译来顶替正在播放提示。  

支持的音频格式：
>"ogg","mp3","wav"
 
可配置的其他参数：  

- randomplay 随机播放
- oneshot 播放一次  
- shownowplaying 显示“正在播放”字样
- nowplayingcolor 设置“正在播放”颜色
- nowplaystyle 设置“正在播放”提示文本

waittime：  
创建一个文件后缀为`.randomplay`的文件，文件名任意即可应用。  

示例：
>ASDFGHJKL.randomplay  
>欢迎来到新艾利都.randomplay


oneshot：  
创建一个文件后缀为`.randomplay`的文件，文件名任意即可应用。  

示例：
>QWERTYU.oneshot  
>Hello,Nico.oneshot  
  

shownowplaying：  
创建一个文件后缀为`.shownowplaying`的文件，文件名任意即可应用。  

示例：
>QWERTYU.shownowplaying  
>ZXCVBN.shownowplaying  
 
 
nowplayingcolor:
创建一个文件后缀为`.nowplayingcolor`的文件，文件名必须设置成一个8位颜色代码。默认值为ffffffff。  

示例：
>ffffffff.nowplayingcolor (不透明白色）  
>ffff0032.nowplayingcolor（几乎全透明淡黄）


nowplaystyle:
创建一个文件后缀为`.nowplaystyle`的文件，文件名并没有限制。插入`{name}`就会使其变成歌曲的名称（不包含路径和后缀）。默认值为`Now Playing: {name}`。  

示例：
>正在播放: {name}   
>AAA - 砖业播放：{name} .nowplayingcolor


##### 8.结尾
最后，再次感谢你使用typingworld！   
游戏使用godot开发，参考了文档的代码。
希望你学业有成，幸福安康。
