import React, { ElementType } from 'react';
import { Tooltip } from '@mui/material';

type OwnProps = {
  disableTooltip: boolean;
  icon: ElementType;
  title: string;
};

type Props = OwnProps;

export const IconButton = ({ icon, title, ...props }: Props) => (
  <Tooltip
    classes={{ tooltip: 'icon-button__tooltip' }}
    enterDelay={0}
    leaveDelay={0}
    TransitionProps={{ timeout: 0 }}
    title={title}
  >
    <span>
      <button
        aria-label={title}
        className="icon-button"
        type="button"
        data-title={title}
        {...props}
      >
        {icon}
      </button>
    </span>
  </Tooltip>
);

export default IconButton;
