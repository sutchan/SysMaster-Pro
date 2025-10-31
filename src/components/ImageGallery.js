/**
 * ImageGallery.js
 * @author Sut
 * @description 用于显示图片和图标的示例组件。
 */
import React from 'react';
import ExampleIcon from './icons/ExampleIcon';

const ImageGallery = () => {
  return (
    <div>
      <h1>图片和图标展示</h1>
      <section>
        <h2>示例图片</h2>
        <img src="/assets/images/example.svg" alt="Example" style={{ width: '100px', height: '100px' }} />
      </section>
      <section>
        <h2>示例图标</h2>
        <ExampleIcon />
      </section>
    </div>
  );
};

export default ImageGallery;
